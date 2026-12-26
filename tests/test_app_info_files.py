"""Every container has its own info.md in a folder next to the project's info.md, and its text matches the whole file."""
from pathlib import Path
import re
import unittest
import yaml

ROOT = Path(__file__).resolve().parents[1]
DEFAULT = re.compile(r'\$\{([A-Za-z0-9_]+):-([^}]*)\}')
BIND = re.compile(r'\$\{([A-Z0-9_]+):-127\.0\.0\.1\}')
CONTAINER_ROW = re.compile(r'^\| \*\*Container\*\* \| `([^`]+)` \|$', re.M)
BLOCK = re.compile(r'<!-- app -->\n(.*?)\n<!-- /app -->', re.S)


def projects():
    return re.search(r'PROJECTS=\(([^)]*)\)', (ROOT / 'scripts/projects.sh').read_text()).group(1).split()


def project_text(project):
    return (ROOT / 'compose' / project / 'info.md').read_text()


def pages(project):
    """{folder name: text} for every app folder inside a project folder."""
    return {p.name: (p / 'info.md').read_text() for p in sorted((ROOT / 'compose' / project).iterdir()) if p.is_dir() and (p / 'info.md').exists()}


def compose_services(project):
    path = ROOT / 'compose' / project / 'compose.yaml'
    return yaml.safe_load(path.read_text())['services'] if path.exists() else {}


def service_ports(project):
    """{container name: (published host ports, bind variables, network_mode)} with the example env applied."""
    env = {}
    example = ROOT / 'compose' / project / '.env.example'
    if example.exists():
        for line in example.read_text().splitlines():
            line = line.strip()
            if line and not line.startswith('#') and '=' in line:
                key, value = line.split('=', 1)
                env[key] = value
    out = {}
    for name, spec in compose_services(project).items():
        ports, binds = set(), []
        for port in spec.get('ports') or []:
            raw = str(port)
            binds += BIND.findall(raw)
            ports.add(int(DEFAULT.sub(lambda m: env.get(m.group(1)) or m.group(2), raw).split('/')[0].split(':')[-2]))
        out[spec.get('container_name', name)] = (ports, binds, spec.get('network_mode'), name)
    return out


def block(text):
    match = BLOCK.search(text)
    return match.group(1).strip() if match else None


class AppPageTests(unittest.TestCase):
    def test_every_container_has_exactly_one_page(self):
        for project in projects():
            found = {}
            for folder, text in pages(project).items():
                match = CONTAINER_ROW.search(text)
                if match:
                    self.assertNotIn(match.group(1), found, f'{project}: two pages for container {match.group(1)}')
                    found[match.group(1)] = folder
            expected = {spec.get('container_name', name) for name, spec in compose_services(project).items()}
            if expected:
                self.assertEqual(set(found), expected, f'{project}: every container needs its own page')
            else:
                self.assertEqual(set(pages(project)), {'immich'}, project)

    def test_only_documentation_lives_in_the_app_folders(self):
        for project in projects():
            for folder in (ROOT / 'compose' / project).iterdir():
                if folder.is_dir():
                    self.assertEqual([p.name for p in folder.iterdir()], ['info.md'], f'{folder.relative_to(ROOT)} must hold documentation only')

    def test_each_page_belongs_to_its_project(self):
        for project in projects():
            for folder, text in pages(project).items():
                where = f'{project}/{folder}'
                self.assertTrue(text.startswith('# '), where)
                self.assertRegex(text, r'(?m)^> .{20,}', where)
                self.assertIn('](../info.md)', text, where)
                self.assertIn(f'./homelab up {project}', text, where)
                self.assertIn(f'compose/{project}/.env', text, where)

    def test_page_text_is_identical_to_the_text_in_the_whole_project_file(self):
        for project in projects():
            whole = project_text(project)
            blocks = [b.strip() for b in BLOCK.findall(whole)]
            for folder, text in pages(project).items():
                where = f'{project}/{folder}'
                shared = block(text)
                self.assertIsNotNone(shared, f'{where}: missing the <!-- app --> block')
                if '| **App** |' in text:
                    self.assertIn(shared, blocks, f'{where}: differs from its section in compose/{project}/info.md; edit both (or regenerate)')
                else:
                    self.assertIn(shared, whole, f'{where}: differs from its entry in compose/{project}/info.md; edit both (or regenerate)')

    def test_the_whole_file_links_to_every_page_and_every_page_to_its_siblings(self):
        for project in projects():
            whole, folders = project_text(project), pages(project)
            for folder, text in folders.items():
                self.assertIn(f']({folder}/info.md)', whole, f'{project}: the whole file does not link to {folder}')
                for other in folders:
                    if other != folder:
                        self.assertIn(f'](../{other}/info.md)', text, f'{project}/{folder} does not link to {other}')

    def test_relative_links_resolve(self):
        for project in projects():
            for folder, text in pages(project).items():
                base = ROOT / 'compose' / project / folder
                for target in re.findall(r'\]\(([^)\s#]+)\)', text):
                    if not target.startswith(('http://', 'https://', 'mailto:')):
                        self.assertTrue((base / target).resolve().exists(), f'{project}/{folder}: broken link {target}')

    def test_addresses_and_ports_on_a_page_are_that_apps_own(self):
        for project in projects():
            ports = service_ports(project)
            for folder, text in pages(project).items():
                match = CONTAINER_ROW.search(text)
                if not match:
                    self.assertEqual(set(map(int, re.findall(r'127\.0\.0\.1:(\d+)', text))) - {2283}, set(), f'{project}/{folder}')
                    continue
                own, binds, mode, _ = ports[match.group(1)]
                shared = set(own)
                if mode and mode.startswith('service:'):  # shares another container's network, so also its ports
                    shared |= next(p for p, b, m, n in ports.values() if n == mode.split(':', 1)[1])
                for port in own:
                    self.assertRegex(text, rf'(?<!\d){port}(?!\d)', f'{project}/{folder}: port {port} is not mentioned')
                for port in map(int, re.findall(r'127\.0\.0\.1:(\d+)', text)):
                    self.assertIn(port, shared, f'{project}/{folder}: 127.0.0.1:{port} is not a port of this app')
                for variable in binds:
                    self.assertIn(f'`{variable}`', text, f'{project}/{folder}: {variable} is not explained')


if __name__ == '__main__':
    unittest.main()
