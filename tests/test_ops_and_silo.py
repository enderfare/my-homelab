"""Wiring checks for Silo, Dozzle and Beszel, and the rules that keep Docker API access siloed."""
from pathlib import Path
import unittest
import yaml

ROOT = Path(__file__).resolve().parents[1]


def load(project):
    return yaml.safe_load((ROOT / f'compose/{project}/compose.yaml').read_text())


class DockerSocketTests(unittest.TestCase):
    def test_only_expected_services_can_reach_the_docker_socket(self):
        """Mounting the socket, /var/run, or the whole host filesystem all expose the Docker API."""
        holders = set()
        for compose in sorted((ROOT / 'compose').glob('*/compose.yaml')):
            for name, service in load(compose.parent.name)['services'].items():
                for volume in service.get('volumes') or []:
                    source = volume['source'] if isinstance(volume, dict) else str(volume).split(':')[0]
                    if source in ('/', '/var/run', '/run') or source.endswith('docker.sock'):
                        holders.add(f'{compose.parent.name}/{name}')
        self.assertEqual(holders, {
            'management/dockge',        # needs full control; private, off the shared network
            'monitoring/cadvisor',      # privileged by design
            'monitoring/node-exporter', # read-only host filesystem view
            'dozzle/dozzle-proxy',      # filtering proxies: GET only
            'beszel/beszel-proxy',
        }, 'a new service reaches the Docker socket: give it a socket proxy instead, or add it here deliberately')


class SocketProxyDesignTests(unittest.TestCase):
    CASES = (('dozzle', 'dozzle-proxy', 'socket', {'CONTAINERS', 'INFO'}, {'dozzle', 'dozzle-proxy'}),
             ('beszel', 'beszel-proxy', 'monitor', {'CONTAINERS', 'IMAGES', 'INFO'}, {'beszel', 'beszel-agent', 'beszel-proxy'}))

    def test_proxies_enable_only_read_endpoints(self):
        for project, name, _, expected, _ in self.CASES:
            with self.subTest(project):
                environment = load(project)['services'][name]['environment']
                self.assertEqual({k for k, v in environment.items() if str(v) == '1'}, expected)
                for dangerous in ('POST', 'EXEC', 'VOLUMES', 'NETWORKS', 'SECRETS', 'SERVICES', 'SWARM', 'SYSTEM', 'ALLOW_START', 'ALLOW_STOP', 'ALLOW_RESTARTS'):
                    self.assertNotIn(dangerous, environment)

    def test_proxies_are_unreachable_from_everything_else(self):
        for project, name, network, _, members in self.CASES:
            with self.subTest(project):
                compose = load(project)
                proxy = compose['services'][name]
                self.assertNotIn('ports', proxy)
                self.assertEqual(proxy['networks'], [network])
                self.assertTrue(compose['networks'][network]['internal'], 'the proxy network must have no route out')
                on_network = {n for n, service in compose['services'].items() if network in service.get('networks', [])}
                self.assertEqual(on_network, members, 'only the tool itself may share the proxy network')

    def test_the_tools_never_mount_the_socket_themselves(self):
        for project, services in (('dozzle', ('dozzle',)), ('beszel', ('beszel', 'beszel-agent'))):
            for name in services:
                for volume in load(project)['services'][name].get('volumes') or []:
                    self.assertNotIn('docker.sock', str(volume), f'{project}/{name}')

    def test_the_tools_are_off_the_shared_networks(self):
        for project in ('dozzle', 'beszel'):
            for name, service in load(project)['services'].items():
                for shared in ('observability', 'media', 'downloads'):
                    self.assertNotIn(shared, service.get('networks', []), f'{project}/{name}')


class DozzleTests(unittest.TestCase):
    def test_it_reads_logs_through_the_proxy_and_login_is_opt_in(self):
        environment = load('dozzle')['services']['dozzle']['environment']
        self.assertEqual(environment['DOZZLE_REMOTE_HOST'], 'tcp://dozzle-proxy:2375')
        self.assertIsNone(environment['DOZZLE_AUTH_PROVIDER'], 'forwarded only when set in .env')
        self.assertEqual(environment['DOZZLE_NO_ANALYTICS'], 'true')
        self.assertNotIn('DOZZLE_ENABLE_ACTIONS', environment)
        self.assertNotIn('DOZZLE_ENABLE_SHELL', environment)


class BeszelTests(unittest.TestCase):
    def setUp(self):
        self.services = load('beszel')['services']

    def test_agent_finds_the_hub_key_and_docker_only_through_the_private_network(self):
        agent = self.services['beszel-agent']
        self.assertEqual(agent['environment']['KEY_FILE'], '/run/beszel/hub.pub')
        self.assertEqual(agent['environment']['DOCKER_HOST'], 'tcp://beszel-proxy:2375')
        self.assertIn('../../appdata/beszel/agent-key:/run/beszel:ro', agent['volumes'])
        self.assertEqual(agent['networks'], ['monitor'])
        self.assertNotIn('ports', agent)

    def test_data_disk_is_reported_without_exposing_its_files(self):
        self.assertIn('../../data/.beszel:/extra-filesystems/data:ro', self.services['beszel-agent']['volumes'])

    def test_hub_creates_its_user_from_a_generated_password_and_is_the_only_published_port(self):
        hub = self.services['beszel']
        self.assertIn('${BESZEL_USER_PASSWORD:?', hub['environment']['USER_PASSWORD'])
        self.assertEqual(hub['ports'], ['${HOST_BIND_IP:-127.0.0.1}:${BESZEL_PORT:-8090}:8090'])
        self.assertEqual(hub['networks'], ['default', 'monitor'])
        published = [name for name, service in self.services.items() if service.get('ports')]
        self.assertEqual(published, ['beszel'])

    def test_no_config_file_is_shipped_because_it_would_delete_systems_added_in_the_ui(self):
        self.assertFalse((ROOT / 'config/beszel').exists())
        self.assertNotIn('config.yml', (ROOT / 'scripts/bootstrap.sh').read_text())


class SiloTests(unittest.TestCase):
    def setUp(self):
        self.service = load('silo')['services']['silo']

    def test_it_gets_time_to_shut_its_embedded_database_down(self):
        self.assertEqual(self.service['stop_grace_period'], '2m')

    def test_secret_key_is_generated_and_least_privilege_is_kept(self):
        self.assertIn('${SILO_SECRET_KEY:?', self.service['environment']['SECRET_KEY'])
        self.assertNotIn('cap_add', self.service)
        self.assertNotIn('privileged', self.service)

    def test_libraries_are_read_only_and_scratch_space_stays_out_of_config(self):
        volumes = self.service['volumes']
        self.assertIn('../../data/media:/mnt/media:ro', volumes)
        self.assertIn('../../data/books:/mnt/books:ro', volumes)
        self.assertIn('../../appdata/silo/config:/config', volumes)
        scratch = [v for v in volumes if '/tmp/silo-' in v]
        self.assertEqual(len(scratch), 2)
        self.assertTrue(all(v.startswith('../../appdata/silo/') and '/config' not in v for v in scratch))

    def test_ports_do_not_clash_with_jellyfin_and_default_to_loopback(self):
        ports = self.service['ports']
        self.assertEqual(len(ports), 3)
        self.assertTrue(all(p.startswith('${HOST_BIND_IP:-127.0.0.1}:') for p in ports))
        self.assertFalse(any(':${SILO_JF_PORT:-8096}' in p for p in ports))


if __name__ == '__main__':
    unittest.main()
