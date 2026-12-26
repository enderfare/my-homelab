"""Wiring checks for the music, yamtrack and seanime projects."""
from pathlib import Path
import unittest
import yaml

ROOT = Path(__file__).resolve().parents[1]


def load(project):
    return yaml.safe_load((ROOT / f'compose/{project}/compose.yaml').read_text())


class MusicTests(unittest.TestCase):
    def setUp(self):
        self.services = load('music')['services']

    def test_multi_scrobbler_scrobbles_to_maloja_with_the_generated_key(self):
        env = self.services['multi-scrobbler']['environment']
        self.assertEqual(env['MALOJA_URL'], 'http://maloja:42010')
        self.assertIn('${MALOJA_API_KEY:?', env['MALOJA_API_KEY'])
        depends = self.services['multi-scrobbler']['depends_on']['maloja']
        self.assertEqual(depends['condition'], 'service_healthy')
        self.assertIn('serverinfo', ' '.join(self.services['maloja']['healthcheck']['test']))

    def test_optional_sources_are_forwarded_only_when_set(self):
        # A YAML null forwards the variable only if .env defines it. An empty-string default would configure
        # a source with an empty URL and fail validation inside Multi-Scrobbler.
        env = self.services['multi-scrobbler']['environment']
        optional = [k for k in env if k.startswith(('JELLYFIN_', 'SPOTIFY_', 'LASTFM_', 'LZ_')) or k == 'BASE_URL']
        self.assertGreaterEqual(len(optional), 10)
        for key in optional:
            self.assertIsNone(env[key], key)

    def test_multi_scrobbler_can_reach_jellyfin_and_runs_as_the_data_owner(self):
        service = self.services['multi-scrobbler']
        self.assertIn('media', service['networks'])
        self.assertEqual(service['user'], '${PUID:-1000}:${PGID:-1000}')

    def test_maloja_uses_a_pinned_style_tag_not_latest(self):
        # Maloja prints a warning at startup when run from :latest.
        for text in (self.services['maloja']['image'], (ROOT / 'compose/music/.env.example').read_text()):
            self.assertNotIn('maloja:latest', text)

    def test_maloja_keeps_everything_in_one_data_directory(self):
        maloja = self.services['maloja']
        self.assertEqual(maloja['environment']['MALOJA_DATA_DIRECTORY'], '/data')
        self.assertIn('../../appdata/maloja:/data', maloja['volumes'])


class YamtrackTests(unittest.TestCase):
    def setUp(self):
        self.services = load('yamtrack')['services']

    def test_redis_is_internal_and_awaited(self):
        redis = self.services['yamtrack-redis']
        self.assertNotIn('ports', redis)
        self.assertNotIn('networks', redis, 'Redis must stay on the project network only')
        app = self.services['yamtrack']
        self.assertEqual(app['depends_on']['yamtrack-redis']['condition'], 'service_healthy')
        self.assertEqual(app['environment']['REDIS_URL'], 'redis://yamtrack-redis:6379')

    def test_provider_keys_do_not_override_built_in_defaults(self):
        env = self.services['yamtrack']['environment']
        for key in ('TMDB_API', 'MAL_API', 'IGDB_ID', 'TRAKT_API', 'ANILIST_ID'):
            self.assertIsNone(env[key], f'{key} must be a pass-through, not an empty default')

    def test_secret_is_generated_and_signups_start_open(self):
        env = self.services['yamtrack']['environment']
        self.assertIn('${YAMTRACK_SECRET:?', env['SECRET'])
        self.assertEqual(env['REGISTRATION'], '${YAMTRACK_REGISTRATION:-true}')
        self.assertIn('YAMTRACK_REGISTRATION=true', (ROOT / 'compose/yamtrack/.env.example').read_text())

    def test_jellyfin_can_reach_the_webhook_endpoint(self):
        self.assertIn('media', self.services['yamtrack']['networks'])


class SeanimeTests(unittest.TestCase):
    def setUp(self):
        self.service = load('seanime')['services']['seanime']

    def test_library_and_downloads_are_read_only_unless_you_opt_in(self):
        mounts = [v for v in self.service['volumes'] if '/data/' in v]
        self.assertEqual(len(mounts), 2)
        for mount in mounts:
            self.assertTrue(mount.endswith(':${SEANIME_LIBRARY_MODE:-ro}'), mount)
        self.assertIn('SEANIME_LIBRARY_MODE=ro', (ROOT / 'compose/seanime/.env.example').read_text())

    def test_paths_match_the_rest_of_the_kit_so_qbittorrent_needs_no_remapping(self):
        targets = {v.split(':')[1] for v in self.service['volumes']}
        self.assertTrue({'/data/media/anime', '/data/downloads'} <= targets)

    def test_it_can_reach_qbittorrent_and_listens_on_all_container_interfaces(self):
        self.assertIn('downloads', self.service['networks'])
        self.assertEqual(self.service['environment']['SEANIME_SERVER_HOST'], '0.0.0.0')
        self.assertEqual(self.service['ports'], ['${HOST_BIND_IP:-127.0.0.1}:${SEANIME_PORT:-43211}:43211'])


if __name__ == '__main__':
    unittest.main()
