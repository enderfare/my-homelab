"""Static checks that keep the compose files, env templates, scripts and docs in agreement."""
from pathlib import Path
import re
import unittest
import yaml

ROOT = Path(__file__).resolve().parents[1]
DEFAULT = re.compile(r'\$\{([A-Za-z0-9_]+):-([^}]*)\}')


def read_env(path):
    values = {}
    if path.exists():
        for line in path.read_text().splitlines():
            line = line.strip()
            if line and not line.startswith('#') and '=' in line:
                key, value = line.split('=', 1)
                values[key.strip()] = value.strip()
    return values


def resolve(text, env):
    return DEFAULT.sub(lambda m: env.get(m.group(1)) or m.group(2), text)


def published_ports():
    """(project, service, bind_ip, host_port, proto) for every published port, with default env applied."""
    entries = []
    for compose in sorted((ROOT / 'compose').glob('*/compose.yaml')):
        env = read_env(compose.parent / '.env.example')
        for service, spec in yaml.safe_load(compose.read_text())['services'].items():
            for port in spec.get('ports') or []:
                text, proto = resolve(str(port), env), 'tcp'
                if '/' in text:
                    text, proto = text.rsplit('/', 1)
                parts = text.split(':')
                if len(parts) == 3:
                    ip, host = parts[0], parts[1]
                elif len(parts) == 2:
                    ip, host = '0.0.0.0', parts[0]
                else:
                    continue
                entries.append((compose.parent.name, service, ip, int(host), proto))
    return entries


class ProjectRegistryTests(unittest.TestCase):
    def registry(self):
        match = re.search(r'PROJECTS=\(([^)]*)\)', (ROOT / 'scripts/projects.sh').read_text())
        return match.group(1).split()

    def test_registry_matches_compose_directories(self):
        projects = self.registry()
        self.assertEqual(len(projects), len(set(projects)))
        directories = {p.name for p in (ROOT / 'compose').iterdir() if p.is_dir()}
        self.assertEqual(set(projects), directories)

    def test_scripts_use_the_shared_registry_instead_of_their_own_list(self):
        for script in ('scripts/stack', 'scripts/backup.sh', 'scripts/setup-wizard.sh'):
            text = (ROOT / script).read_text()
            self.assertIn('scripts/projects.sh', text, script)
            self.assertIsNone(re.search(r'^\s*(PROJECTS|STACKS)=\([a-z]', text, re.M), f'{script} defines its own list')

    def test_wizard_descriptions_line_up_with_projects(self):
        wizard = (ROOT / 'scripts/setup-wizard.sh').read_text()
        block = re.search(r'DESCRIPTIONS=\((.*?)\n\)', wizard, re.S).group(1)
        self.assertEqual(len(re.findall(r'^\s*".*"\s*$', block, re.M)), len(self.registry()))

    def test_wizard_presets_only_name_known_projects(self):
        wizard = (ROOT / 'scripts/setup-wizard.sh').read_text()
        known = set(self.registry())
        for names in re.findall(r'selected=\(([a-z -]+)\);;', wizard):
            self.assertTrue(set(names.split()) <= known, names)

    def test_readme_mentions_every_project(self):
        readme = (ROOT / 'README.md').read_text()
        for project in self.registry():
            self.assertIn(project, readme)


class PortTests(unittest.TestCase):
    def test_default_host_ports_do_not_collide(self):
        entries = published_ports()
        for i, (proj_a, svc_a, ip_a, port_a, proto_a) in enumerate(entries):
            for proj_b, svc_b, ip_b, port_b, proto_b in entries[i + 1:]:
                if (port_a, proto_a) != (port_b, proto_b):
                    continue
                overlap = ip_a == ip_b or '0.0.0.0' in (ip_a, ip_b)
                self.assertFalse(overlap, f'{proj_a}/{svc_a} and {proj_b}/{svc_b} both publish {ip_a}:{port_a}/{proto_a}')

    def test_every_published_port_defaults_to_loopback(self):
        for project, service, ip, port, _ in published_ports():
            self.assertEqual(ip, '127.0.0.1', f'{project}/{service}:{port} must default to loopback')

    def test_ports_doc_lists_every_published_port(self):
        doc = (ROOT / 'docs/PORTS.md').read_text()
        for project, service, _, port, _ in published_ports():
            self.assertRegex(doc, rf'(?<!\d){port}(?!\d)', f'docs/PORTS.md is missing {project}/{service} port {port}')

    def test_homepage_links_point_at_published_ports(self):
        known = {port for *_, port, _ in published_ports()} | {2283}  # Immich is installed separately
        services = (ROOT / 'config/homepage/services.yaml').read_text()
        for port in re.findall(r'SERVER-IP:(\d+)', services):
            self.assertIn(int(port), known, f'Homepage links to unpublished port {port}')

    def test_homepage_layout_covers_every_group(self):
        groups = [list(group)[0] for group in yaml.safe_load((ROOT / 'config/homepage/services.yaml').read_text())]
        layout = yaml.safe_load((ROOT / 'config/homepage/settings.yaml').read_text())['layout']
        self.assertEqual(set(groups), set(layout))


class EnvTemplateTests(unittest.TestCase):
    def test_required_variables_exist_in_env_examples(self):
        required = re.compile(r'\$\{([A-Za-z0-9_]+):\?')
        for compose in (ROOT / 'compose').glob('*/compose.yaml'):
            env = read_env(compose.parent / '.env.example')
            for variable in required.findall(compose.read_text()):
                self.assertIn(variable, env, f'{compose.parent.name}/.env.example must define {variable}')

    def test_every_generated_placeholder_is_handled_by_bootstrap(self):
        bootstrap = (ROOT / 'scripts/bootstrap.sh').read_text()
        handled = set(re.findall(r"'(CHANGE_ME_[A-Z0-9_]+)'", bootstrap))
        for example in (ROOT / 'compose').glob('*/.env.example'):
            for key, value in read_env(example).items():
                if value.startswith('CHANGE_ME_'):
                    self.assertIn(value, handled, f'{example.parent.name}: bootstrap never replaces {value}')
                if value == 'AUTO':
                    self.assertIn(key, {'PUID', 'PGID', 'TZ'}, f'{example.parent.name}: nothing resolves {key}=AUTO')

    def test_livekit_webhook_key_matches_the_default_api_key(self):
        livekit = yaml.safe_load((ROOT / 'compose/amphitheatre/livekit.yaml').read_text())
        env = read_env(ROOT / 'compose/amphitheatre/.env.example')
        self.assertEqual(livekit['webhook']['api_key'], env['LIVEKIT_API_KEY'])

    def test_no_author_specific_timezone_default(self):
        for path in list((ROOT / 'compose').rglob('*.yaml')) + list((ROOT / 'compose').rglob('.env.example')) + list((ROOT / 'scripts').iterdir()):
            self.assertNotIn('Europe/Madrid', path.read_text(), str(path))


class DocumentationTests(unittest.TestCase):
    def test_every_documented_cli_command_exists(self):
        cli = (ROOT / 'homelab').read_text()
        known = {name for group in re.findall(r'^  ([A-Za-z|-]+)\)', cli, re.M) for name in group.split('|')}
        sources = [ROOT / 'README.md', ROOT / 'CHANGELOG.md', ROOT / 'config/homepage/services.yaml']
        sources += list((ROOT / 'docs').glob('*.md')) + list((ROOT / 'compose').glob('*/info.md')) + list((ROOT / 'compose').glob('*/*/info.md')) + [p for p in (ROOT / 'scripts').iterdir() if p.is_file()]
        for path in sources:
            for command in re.findall(r'\./homelab ([a-z][a-z-]*)', path.read_text()):
                self.assertIn(command, known, f'{path.relative_to(ROOT)} mentions "./homelab {command}", which does not exist')

    def test_documented_environment_switches_are_implemented(self):
        code = ''.join(p.read_text() for p in (ROOT / 'scripts').iterdir() if p.is_file())
        for name in re.findall(r'^  (HOMELAB_[A-Z_]+)', (ROOT / 'homelab').read_text(), re.M):
            self.assertIn(name, code, f'{name} is documented in ./homelab help but not used by any script')


if __name__ == '__main__':
    unittest.main()
