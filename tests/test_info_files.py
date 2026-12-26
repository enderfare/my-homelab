"""Every project folder explains, in info.md, what each of its apps is, and the files cannot drift from the Compose files."""
from pathlib import Path
import re
import unittest
import yaml

ROOT = Path(__file__).resolve().parents[1]
DEFAULT = re.compile(r'\$\{([A-Za-z0-9_]+):-([^}]*)\}')
BIND = re.compile(r'\$\{([A-Z0-9_]+):-127\.0\.0\.1\}')
PLAIN_SECTIONS = {'Supporting services', 'How the apps fit together', 'Good to know', 'More'}


def projects():
    return re.search(r'PROJECTS=\(([^)]*)\)', (ROOT / 'scripts/projects.sh').read_text()).group(1).split()


def info(project):
    return (ROOT / 'compose' / project / 'info.md').read_text()


def compose_services(project):
    path = ROOT / 'compose' / project / 'compose.yaml'
    return yaml.safe_load(path.read_text())['services'] if path.exists() else {}


def env_example(project):
    env = {}
    path = ROOT / 'compose' / project / '.env.example'
    if path.exists():
        for line in path.read_text().splitlines():
            line = line.strip()
            if line and not line.startswith('#') and '=' in line:
                key, value = line.split('=', 1)
                env[key] = value
    return env


def published_host_ports(project):
    env, ports = env_example(project), set()
    for spec in compose_services(project).values():
        for port in spec.get('ports') or []:
            text = DEFAULT.sub(lambda m: env.get(m.group(1)) or m.group(2), str(port)).split('/')[0]
            parts = text.split(':')
            ports.add(int(parts[-2]))
    return ports


def sections(text):
    """(title, body) for every '## ' section."""
    parts = re.split(r'^## (.+)$', text, flags=re.M)
    return list(zip(parts[1::2], parts[2::2]))


class InfoFileTests(unittest.TestCase):
    def test_every_project_has_an_info_file(self):
        for project in projects():
            self.assertTrue((ROOT / 'compose' / project / 'info.md').is_file(), f'compose/{project}/info.md is missing')

    def test_each_file_says_what_the_project_is_and_how_to_start_it(self):
        for project in projects():
            text = info(project)
            self.assertTrue(text.startswith('# '), project)
            self.assertRegex(text, r'(?m)^> .{30,}', f'{project}: needs a one-line summary')
            self.assertIn(f'./homelab up {project}', text, project)
            self.assertIn(f'compose/{project}/.env', text, project)

    def test_every_container_is_named(self):
        for project in projects():
            text = info(project)
            for service, spec in compose_services(project).items():
                container = spec.get('container_name', service)
                self.assertIn(f'`{container}`', text, f'{project}: container {container} is not explained in info.md')

    def test_every_published_port_is_mentioned(self):
        for project in projects():
            text = info(project)
            for port in published_host_ports(project):
                self.assertRegex(text, rf'(?<!\d){port}(?!\d)', f'{project}: port {port} is not mentioned in info.md')

    def test_no_address_points_at_a_port_that_is_not_published(self):
        for project in projects():
            allowed = published_host_ports(project) | ({2283} if project == 'immich' else set())
            for port in re.findall(r'127\.0\.0\.1:(\d+)', info(project)):
                self.assertIn(int(port), allowed, f'{project}: info.md mentions 127.0.0.1:{port}, which is not published')

    def test_bind_address_variables_are_named(self):
        for project in projects():
            text = info(project)
            for spec in compose_services(project).values():
                for port in spec.get('ports') or []:
                    for variable in BIND.findall(str(port)):
                        self.assertIn(f'`{variable}`', text, f'{project}: {variable} is not explained')

    def test_each_app_section_has_a_description_a_role_and_a_link(self):
        for project in projects():
            apps = [(t, b) for t, b in sections(info(project)) if t not in PLAIN_SECTIONS]
            self.assertTrue(apps, project)
            for title, body in apps:
                self.assertIn('**In this kit:**', body, f'{project}/{title}')
                self.assertRegex(body, r'\*\*Learn more:\*\* \[[^\]]+\]\(https://', f'{project}/{title}: needs a link to the upstream project')
                description = re.sub(r'<!--.*?-->', '', body).strip().split('\n\n')[1].strip()
                self.assertGreater(len(description), 80, f'{project}/{title}: description is too short')

    def test_links_inside_the_repository_resolve(self):
        for project in projects():
            folder = ROOT / 'compose' / project
            for target in re.findall(r'\]\(([^)\s#]+)\)', info(project)):
                if target.startswith(('http://', 'https://', 'mailto:')):
                    continue
                self.assertTrue((folder / target).resolve().exists(), f'{project}: broken link {target}')

    def test_readme_links_every_info_file(self):
        readme = (ROOT / 'README.md').read_text()
        for project in projects():
            self.assertIn(f'(compose/{project}/info.md)', readme, project)


if __name__ == '__main__':
    unittest.main()
