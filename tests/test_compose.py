from pathlib import Path
import re
import unittest
import yaml

ROOT = Path(__file__).resolve().parents[1]
EXPECTED = {
    'media', 'downloads', 'youtube', 'books', 'file-sharing', 'file-server',
    'tdarr', 'security', 'management', 'monitoring', 'automation',
    'vocechat', 'amphitheatre', 'homebrewery'
}

class ComposeTemplateTests(unittest.TestCase):
    def test_expected_projects_exist(self):
        present = {p.name for p in (ROOT / 'compose').iterdir() if (p / 'compose.yaml').exists()}
        self.assertTrue(EXPECTED.issubset(present), f'Missing: {EXPECTED-present}')

    def test_compose_yaml_parses_and_services_have_images(self):
        for path in (ROOT / 'compose').glob('*/compose.yaml'):
            with self.subTest(path=path):
                obj = yaml.safe_load(path.read_text())
                self.assertIsInstance(obj, dict)
                self.assertIn('services', obj)
                self.assertTrue(obj['services'])
                for name, service in obj['services'].items():
                    self.assertIn('image', service, f'{path}: {name} has no image')

    def test_no_published_internal_database_ports(self):
        for path in (ROOT / 'compose').glob('*/compose.yaml'):
            obj = yaml.safe_load(path.read_text())
            for name in ('archivist-es', 'archivist-redis'):
                if name in obj['services']:
                    self.assertFalse(obj['services'][name].get('ports'), f'{name} must not publish host ports')

    def test_qbittorrent_uses_gluetun_network_namespace(self):
        obj = yaml.safe_load((ROOT/'compose/downloads/compose.yaml').read_text())
        self.assertEqual(obj['services']['qbittorrent'].get('network_mode'), 'service:gluetun')

    def test_gluetun_has_healthcheck_for_qbittorrent_dependency(self):
        obj = yaml.safe_load((ROOT/'compose/downloads/compose.yaml').read_text())
        self.assertIn('healthcheck', obj['services']['gluetun'])
        self.assertEqual(obj['services']['qbittorrent']['depends_on']['gluetun']['condition'], 'service_healthy')

    def test_jellyfin_default_bind_is_loopback(self):
        text = (ROOT/'compose/media/compose.yaml').read_text()
        self.assertIn('${JELLYFIN_BIND_IP:-127.0.0.1}', text)
        self.assertNotIn('${JELLYFIN_BIND_IP:-0.0.0.0}', text)

    def test_runtime_configs_are_not_mounted_from_tracked_templates(self):
        file_server = yaml.safe_load((ROOT/'compose/file-server/compose.yaml').read_text())
        management = yaml.safe_load((ROOT/'compose/management/compose.yaml').read_text())
        self.assertIn('../../appdata/copyparty/config:/cfg:ro', file_server['services']['copyparty']['volumes'])
        self.assertIn('../../appdata/homepage/config:/app/config:ro', management['services']['homepage']['volumes'])
        template = (ROOT/'config/copyparty/copyparty.conf').read_text()
        self.assertIn('REPLACE_WITH_A_LONG_UNIQUE_PASSWORD', template)

    def test_dockge_mounts_repository_root(self):
        obj = yaml.safe_load((ROOT/'compose/management/compose.yaml').read_text())
        volumes = obj['services']['dockge']['volumes']
        self.assertTrue(any('../..:/opt/homelab' in str(v) for v in volumes))
        self.assertEqual(obj['services']['dockge']['environment']['DOCKGE_STACKS_DIR'], '/opt/homelab/compose')

    def test_movie_chat_and_homebrewery_data_are_persisted(self):
        voce = yaml.safe_load((ROOT/'compose/vocechat/compose.yaml').read_text())
        amph = yaml.safe_load((ROOT/'compose/amphitheatre/compose.yaml').read_text())
        home = yaml.safe_load((ROOT/'compose/homebrewery/compose.yaml').read_text())
        self.assertIn('../../appdata/vocechat/data:/home/vocechat-server/data', voce['services']['vocechat']['volumes'])
        self.assertIn('../../appdata/amphitheatre/data:/app/data', amph['services']['app']['volumes'])
        self.assertIn('../../appdata/homebrewery/mongo:/data/db', home['services']['mongodb']['volumes'])
        self.assertIn('127.0.0.1', str(voce['services']['vocechat']['ports']))
        self.assertIn('127.0.0.1', str(home['services']['homebrewery']['ports']))

    def test_sensitive_services_default_to_loopback(self):
        targets = {
            'security': 'vaultwarden',
            'management': 'dockge',
            'file-server': 'copyparty',
            'file-sharing': 'pingvin-share-x',
        }
        for project, service in targets.items():
            obj = yaml.safe_load((ROOT/f'compose/{project}/compose.yaml').read_text())
            ports = obj['services'][service].get('ports', [])
            self.assertTrue(any('127.0.0.1' in str(p) for p in ports), f'{service} should default to loopback')

if __name__ == '__main__':
    unittest.main()
