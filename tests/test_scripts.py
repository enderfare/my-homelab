"""Behaviour tests for the shell scripts, run against stub docker/restic/curl executables.

No Docker daemon is needed: every stub appends its call to a log, so the tests can assert what the
scripts would have done and in which order. The scripts run with a PATH that contains only the stubs
and a short list of real tools, so the result never depends on what is installed on the test machine.
"""
import base64
import http.server
import json
import hashlib
import threading
import shutil
import subprocess
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]

REAL_TOOLS = ('bash', 'env', 'sh', 'date', 'dirname', 'basename', 'mkdir', 'rm', 'cp', 'mv', 'touch', 'chmod',
              'find', 'python3', 'grep', 'sed', 'tail', 'head', 'cut', 'cat', 'sha256sum', 'uname', 'id',
              'tr', 'sort', 'awk', 'ls', 'openssl', 'hostname', 'wc', 'chown')

DOCKER_STUB = r'''
echo "docker $*" >> "$STUB_LOG"
has() { local w="$1"; shift; local x; for x in "$@"; do [[ "$x" == "$w" ]] && return 0; done; return 1; }
project() { local a; for a in "$@"; do if [[ "$a" == label=com.docker.compose.project=* ]]; then echo "${a##*=}"; return; fi; done; }
case "${1:-}" in
  compose)
    echo "env HOMELAB_ROOT=${HOMELAB_ROOT:-unset}" >> "$STUB_LOG"
    if [[ "${2:-}" == version ]]; then echo "Docker Compose version v2.99.0"; exit 0; fi
    if has up "$@" && [[ -n "${STUB_FAIL_UP:-}" ]]; then echo "up failed (stub)" >&2; exit 1; fi
    exit 0 ;;
  info)
    if [[ "$*" == *Runtimes* ]]; then
      if [[ -n "${STUB_NVIDIA_RUNTIME:-}" ]]; then echo '{"nvidia":{},"runc":{}}'; else echo '{"runc":{}}'; fi
    fi
    exit 0 ;;
  ps)
    p="$(project "$@")"
    if has -aq "$@" || has -a "$@"; then list="${STUB_DEPLOYED:-}"; else list="${STUB_RUNNING:-}"; fi
    for x in $list; do if [[ "$x" == "$p" ]]; then echo "cid-$p"; fi; done
    exit 0 ;;
  stop)
    if [[ " $* " == *" ${STUB_FAIL_STOP:-__none__} "* ]]; then echo "stop failed (stub)" >&2; exit 1; fi
    exit 0 ;;
  start)
    if [[ " $* " == *" ${STUB_FAIL_START:-__none__} "* ]]; then echo "start failed (stub)" >&2; exit 1; fi
    exit 0 ;;
  inspect)
    if [[ "$*" == *StopTimeout* ]]; then echo "${STUB_STOP_TIMEOUT:-}"; exit 0; fi
    [[ -n "${STUB_ES:-}" ]] || exit 1
    if [[ "$*" == *State.Running* ]]; then echo true; elif [[ "$*" == *IPAddress* ]]; then echo 10.9.8.7; fi
    exit 0 ;;
  image)
    if [[ "${2:-}" == inspect ]]; then ref="${*: -1}"; echo "${ref%%:*}@sha256:$(printf '%s' "$ref" | sha256sum | cut -d' ' -f1)"; fi
    exit 0 ;;
  *) exit 0 ;;
esac
'''

RESTIC_STUB = r'''
echo "restic $*" >> "$STUB_LOG"
if [[ "${1:-}" == "${STUB_RESTIC_FAIL:-__none__}" ]]; then echo "restic $1 failed (stub)" >&2; exit 1; fi
exit 0
'''

CURL_STUB = r'''
echo "curl $*" >> "$STUB_LOG"
args="$*"
if [[ "$args" == *wait_for_completion* ]]; then
  if [[ -n "${STUB_ES_BAD:-}" ]]; then echo '{"snapshot":{"state":"PARTIAL","shards":{"failed":2}}}'
  else echo '{"snapshot":{"state":"SUCCESS","shards":{"failed":0}}}'; fi
elif [[ "$args" == *"_snapshot/homelab/_all"* && -n "${STUB_SNAPSHOTS:-}" ]]; then
  cat "$STUB_SNAPSHOTS"
fi
exit 0
'''


class FakeBeszelHub:
    """Just enough of the Beszel hub's REST API (verified against the real hub) for beszel-register.sh."""

    def __init__(self, password):
        self.password, self.systems, self.created, self._closed = password, [], [], False
        hub = self

        class Handler(http.server.BaseHTTPRequestHandler):
            def log_message(self, *args):
                pass

            def _send(self, code, payload):
                body = json.dumps(payload).encode()
                self.send_response(code)
                self.send_header('Content-Type', 'application/json')
                self.send_header('Content-Length', str(len(body)))
                self.end_headers()
                self.wfile.write(body)

            def do_GET(self):
                if self.path == '/api/health':
                    return self._send(200, {'code': 200})
                if self.path.startswith('/api/collections/systems/records'):
                    return self._send(200, {'items': hub.systems})
                self._send(404, {})

            def do_POST(self):
                body = json.loads(self.rfile.read(int(self.headers['Content-Length'])))
                if self.path == '/api/collections/users/auth-with-password':
                    if body.get('password') != hub.password:
                        return self._send(400, {'message': 'Failed to authenticate.'})
                    return self._send(200, {'token': 'T', 'record': {'id': 'user1'}})
                if self.path == '/api/collections/systems/records':
                    hub.created.append((self.headers.get('Authorization'), body))
                    return self._send(200, body)
                self._send(404, {})

        self.server = http.server.ThreadingHTTPServer(('127.0.0.1', 0), Handler)
        self.url = f'http://127.0.0.1:{self.server.server_address[1]}'
        threading.Thread(target=self.server.serve_forever, daemon=True).start()

    def close(self):
        if not self._closed:
            self._closed = True
            self.server.shutdown()
            self.server.server_close()


class Sandbox:
    """A throw-away copy of the repository plus stub executables and a call log."""

    def __init__(self, test):
        self.tmp = Path(tempfile.mkdtemp(prefix='homelab-test-'))
        test.addCleanup(shutil.rmtree, self.tmp, True)
        self.root = self.tmp / 'repo'
        self.bin = self.tmp / 'bin'
        self.log = self.tmp / 'calls.log'
        self.bin.mkdir()
        self.log.write_text('')
        for name in ('scripts', 'compose', 'config'):
            shutil.copytree(ROOT / name, self.root / name)
        shutil.copy2(ROOT / 'homelab', self.root / 'homelab')
        for tool in REAL_TOOLS:
            found = shutil.which(tool)
            if found:
                (self.bin / tool).symlink_to(found)
        self.stub('docker', DOCKER_STUB)
        self.stub('restic', RESTIC_STUB)
        self.stub('curl', CURL_STUB)
        self.env = {'PATH': str(self.bin), 'HOME': str(self.tmp), 'STUB_LOG': str(self.log), 'LC_ALL': 'C'}

    def stub(self, name, body):
        path = self.bin / name
        if path.exists() or path.is_symlink():
            path.unlink()
        path.write_text('#!/usr/bin/env bash\n' + body)
        path.chmod(0o755)

    def write(self, rel, text):
        path = self.root / rel
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(text)
        return path

    def fill_env(self, project, **overrides):
        """Create compose/<project>/.env from the example with every placeholder resolved."""
        lines = []
        for line in (self.root / 'compose' / project / '.env.example').read_text().splitlines():
            if '=' in line and not line.lstrip().startswith('#'):
                key, value = line.split('=', 1)
                if value == 'AUTO':
                    value = 'Etc/UTC' if key == 'TZ' else '1000'
                elif value.startswith(('CHANGE_ME_', 'REPLACE_WITH_')):
                    value = 'filled-in-' + 'x' * 30
                if key in overrides:
                    value = str(overrides.pop(key))
                line = f'{key}={value}'
            lines.append(line)
        lines += [f'{key}={value}' for key, value in overrides.items()]
        return self.write(f'compose/{project}/.env', '\n'.join(lines) + '\n')

    def run(self, *args, **env):
        merged = dict(self.env)
        merged.update({key: str(value) for key, value in env.items()})
        return subprocess.run([str(a) for a in args], cwd=self.root, env=merged, capture_output=True, text=True, timeout=120)

    def calls(self):
        return [line for line in self.log.read_text().splitlines() if line]

    def index(self, test, prefix, contains=''):
        for i, line in enumerate(self.calls()):
            if line.startswith(prefix) and contains in line:
                return i
        test.fail(f'no logged call starting with {prefix!r} containing {contains!r}:\n' + '\n'.join(self.calls()))


class BackupTests(unittest.TestCase):
    def setUp(self):
        self.sb = Sandbox(self)
        (self.sb.tmp / 'password').write_text('pw\n')
        self.restic_env = self.sb.write('restic-env', (
            f'RESTIC_REPOSITORY={self.sb.tmp}/store\nRESTIC_PASSWORD_FILE={self.sb.tmp}/password\n'
            'NTFY_URL=http://ntfy.test\nNTFY_TOPIC=backups\n'))

    def backup(self, **env):
        return self.sb.run(self.sb.root / 'scripts/backup.sh', RESTIC_ENV_FILE=self.restic_env, **env)

    def test_services_restart_right_after_the_copy_not_after_prune_and_check(self):
        result = self.backup(STUB_RUNNING='media downloads')
        self.assertEqual(result.returncode, 0, result.stderr)
        at = lambda prefix, contains='': self.sb.index(self, prefix, contains)
        stops = (at('docker stop', 'cid-media'), at('docker stop', 'cid-downloads'))
        starts = (at('docker start', 'cid-downloads'), at('docker start', 'cid-media'))
        self.assertLess(max(stops), at('restic backup'))
        self.assertLess(at('restic backup'), min(starts))
        self.assertLess(max(starts), at('restic forget'))
        self.assertLess(at('restic forget'), at('restic check'))
        self.assertLess(starts[0], starts[1], 'containers restart in the reverse of the order they were stopped')
        self.assertGreater(at('curl'), max(starts), 'the notice must be sent after ntfy has been restarted')

    def test_rebuildable_caches_and_raw_databases_are_excluded(self):
        self.assertEqual(self.backup().returncode, 0)
        line = self.sb.calls()[self.sb.index(self, 'restic backup')]
        for rel in ('appdata/tdarr/transcode', 'appdata/jellyfin/cache', 'appdata/immich-postgres', 'appdata/tubearchivist/es',
                    'appdata/silo/transcode', 'appdata/silo/download-artifacts'):
            self.assertIn(f'--exclude {self.sb.root}/{rel}', line)

    def test_failed_backup_still_restarts_services_before_reporting(self):
        result = self.backup(STUB_RUNNING='media', STUB_RESTIC_FAIL='backup')
        self.assertNotEqual(result.returncode, 0)
        start = self.sb.index(self, 'docker start', 'cid-media')
        notice = self.sb.index(self, 'curl', 'FAILED')
        self.assertLess(start, notice)
        self.assertNotIn('restic forget', '\n'.join(self.sb.calls()))

    def test_container_whose_stop_fails_is_still_restarted(self):
        result = self.backup(STUB_RUNNING='media downloads', STUB_FAIL_STOP='cid-downloads')
        self.assertNotEqual(result.returncode, 0)
        self.sb.index(self, 'docker start', 'cid-downloads')
        self.sb.index(self, 'docker start', 'cid-media')

    def test_each_container_gets_its_own_stop_timeout_but_never_less_than_30_seconds(self):
        for configured, expected in (('120', '120'), ('5', '30'), ('', '30')):
            with self.subTest(configured or 'none'):
                sb = Sandbox(self)
                (sb.tmp / 'password').write_text('pw\n')
                env_file = sb.write('restic-env', f'RESTIC_REPOSITORY={sb.tmp}/store\nRESTIC_PASSWORD_FILE={sb.tmp}/password\n')
                result = sb.run(sb.root / 'scripts/backup.sh', RESTIC_ENV_FILE=env_file, STUB_RUNNING='silo', STUB_STOP_TIMEOUT=configured)
                self.assertEqual(result.returncode, 0, result.stderr)
                self.assertIn(f'docker stop -t {expected} cid-silo', sb.calls())

    def test_a_service_that_will_not_restart_is_reported_not_hidden(self):
        result = self.backup(STUB_RUNNING='media downloads', STUB_FAIL_START='cid-media')
        self.assertEqual(result.returncode, 0, 'the backup itself succeeded')
        self.assertIn('could not restart container cid-media', result.stderr)
        notice = self.sb.calls()[self.sb.index(self, 'curl', 'did not restart')]
        self.assertIn('1 container(s) did not restart', notice)

    def es_setup(self):
        self.sb.fill_env('youtube', ELASTIC_PASSWORD='secret-pw')
        snapshots = [{'snapshot': f'homelab-{i}', 'start_time_in_millis': i} for i in range(1, 6)]
        snapshots.append({'snapshot': 'manual-keep', 'start_time_in_millis': 0})
        return self.sb.write('snapshots.json', json.dumps({'snapshots': snapshots}))

    def test_old_elasticsearch_snapshots_are_pruned_but_foreign_ones_are_not(self):
        listing = self.es_setup()
        result = self.backup(STUB_ES=1, STUB_SNAPSHOTS=listing, KEEP_ES_SNAPSHOTS=2, STUB_RUNNING='youtube')
        self.assertEqual(result.returncode, 0, result.stderr)
        deleted = sorted(line.rsplit('/', 1)[1] for line in self.sb.calls() if '-X DELETE' in line)
        self.assertEqual(deleted, ['homelab-1', 'homelab-2', 'homelab-3'])
        # the snapshot is taken while Elasticsearch is still running
        self.assertLess(self.sb.index(self, 'curl', 'wait_for_completion'), self.sb.index(self, 'docker stop'))

    def test_incomplete_elasticsearch_snapshot_aborts_the_backup(self):
        listing = self.es_setup()
        result = self.backup(STUB_ES=1, STUB_SNAPSHOTS=listing, STUB_ES_BAD=1)
        self.assertNotEqual(result.returncode, 0)
        self.assertNotIn('restic backup', '\n'.join(self.sb.calls()))


class StackTests(unittest.TestCase):
    def setUp(self):
        self.sb = Sandbox(self)

    def stack(self, *args, **env):
        return self.sb.run(self.sb.root / 'scripts/stack', *args, **env)

    def up_calls(self):
        return [line for line in self.sb.calls() if line.startswith('docker compose') and ' up ' in line]

    def test_up_refuses_placeholder_values(self):
        shutil.copy(self.sb.root / 'compose/downloads/.env.example', self.sb.root / 'compose/downloads/.env')
        result = self.stack('up', 'downloads')
        self.assertNotEqual(result.returncode, 0)
        self.assertIn('placeholder', result.stderr)
        self.assertIn('VPN_SERVICE_PROVIDER', result.stderr)
        self.assertEqual(self.up_calls(), [])

    def test_placeholder_guard_can_be_overridden(self):
        shutil.copy(self.sb.root / 'compose/downloads/.env.example', self.sb.root / 'compose/downloads/.env')
        result = self.stack('up', 'downloads', HOMELAB_ALLOW_PLACEHOLDERS='true')
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(len(self.up_calls()), 1)
        self.assertIn('--project-name downloads', self.up_calls()[0])
        self.assertIn('up -d --build', self.up_calls()[0])

    def test_unresolved_auto_values_count_as_placeholders(self):
        shutil.copy(self.sb.root / 'compose/media/.env.example', self.sb.root / 'compose/media/.env')
        result = self.stack('up', 'media')
        self.assertNotEqual(result.returncode, 0)
        self.assertIn('PUID', result.stderr)

    def test_up_all_keeps_going_after_a_failure_and_reports_it(self):
        self.sb.fill_env('media', HOMELAB_GPU='none')
        shutil.copy(self.sb.root / 'compose/downloads/.env.example', self.sb.root / 'compose/downloads/.env')
        result = self.stack('up', 'all')
        self.assertEqual(result.returncode, 1)
        self.assertIn('Failed:', result.stderr)
        self.assertIn('downloads', result.stderr.split('Failed:')[1])
        self.assertTrue(any('--project-name media' in line for line in self.up_calls()), 'media must still be started')

    def test_repository_path_is_exported_for_compose(self):
        self.sb.fill_env('media', HOMELAB_GPU='none')
        self.assertEqual(self.stack('up', 'media').returncode, 0)
        self.assertIn(f'env HOMELAB_ROOT={self.sb.root}', self.sb.calls())

    def test_gpu_overlay_selection(self):
        cases = [
            ('nvidia in .env', dict(file='nvidia'), {}, False, False, True),
            ('none in .env', dict(file='none'), {}, True, True, False),
            ('shell setting wins over .env', dict(file='nvidia'), dict(HOMELAB_GPU='none'), True, True, False),
            ('auto without nvidia-smi', dict(file='auto'), {}, False, True, False),
            ('auto with GPU and runtime', dict(file='auto'), {}, True, True, True),
            ('auto with GPU but no Docker runtime', dict(file='auto'), {}, True, False, False),
        ]
        for label, cfg, shell_env, smi, runtime, expected in cases:
            with self.subTest(label):
                sb = Sandbox(self)
                sb.fill_env('media', HOMELAB_GPU=cfg['file'])
                if smi:
                    sb.stub('nvidia-smi', 'exit 0')
                env = dict(shell_env)
                if runtime:
                    env['STUB_NVIDIA_RUNTIME'] = '1'
                result = sb.run(sb.root / 'scripts/stack', 'up', 'media', **env)
                self.assertEqual(result.returncode, 0, result.stderr)
                used = any('compose.nvidia.yaml' in line for line in sb.calls())
                self.assertEqual(used, expected, '\n'.join(sb.calls()))

    def test_invalid_gpu_mode_is_rejected(self):
        self.sb.fill_env('media', HOMELAB_GPU='banana')
        result = self.stack('up', 'media')
        self.assertEqual(result.returncode, 2)
        self.assertIn('Invalid HOMELAB_GPU', result.stderr)

    def test_projects_without_an_overlay_never_get_one(self):
        self.sb.fill_env('books')
        self.assertEqual(self.stack('up', 'books', HOMELAB_GPU='nvidia').returncode, 0)
        self.assertFalse(any('nvidia' in line for line in self.sb.calls()))

    def test_wait_for_health_is_opt_in(self):
        self.sb.fill_env('books')
        self.stack('up', 'books')
        self.assertNotIn('--wait', self.up_calls()[0])
        self.stack('up', 'books', HOMELAB_WAIT='true', HOMELAB_WAIT_TIMEOUT='45')
        self.assertIn('--wait --wait-timeout 45', self.up_calls()[1])

    def test_lock_file_is_passed_to_compose(self):
        self.sb.fill_env('books')
        self.sb.write('locks/books.env', 'IMAGE_BOOKS_KAVITA=x@sha256:abc\n')
        self.stack('up', 'books')
        self.assertIn(f'--env-file {self.sb.root}/locks/books.env', self.up_calls()[0])

    def test_unknown_project_prints_usage(self):
        result = self.stack('up', 'nonsense')
        self.assertEqual(result.returncode, 2)
        self.assertIn('Usage', result.stdout)


class LockTests(unittest.TestCase):
    def setUp(self):
        self.sb = Sandbox(self)

    def test_image_tag_set_in_env_wins_over_the_template_default(self):
        self.sb.fill_env('amphitheatre', IMAGE_AMPHITHEATRE='simstosh/amphitheatre:2.1.0')
        result = self.sb.run(self.sb.root / 'scripts/lock-images.sh', 'amphitheatre')
        self.assertEqual(result.returncode, 0, result.stderr)
        pulls = [line for line in self.sb.calls() if line.startswith('docker pull')]
        self.assertIn('docker pull simstosh/amphitheatre:2.1.0', pulls)
        self.assertNotIn('docker pull simstosh/amphitheatre:2.0.2', pulls)
        lock = (self.sb.root / 'locks/amphitheatre.env').read_text()
        digest = hashlib.sha256(b'simstosh/amphitheatre:2.1.0').hexdigest()
        self.assertIn(f'IMAGE_AMPHITHEATRE=simstosh/amphitheatre@sha256:{digest}', lock)
        self.assertIn('# IMAGE_AMPHITHEATRE was simstosh/amphitheatre:2.1.0', lock)

    def test_template_default_is_used_when_env_sets_nothing(self):
        self.sb.fill_env('vocechat')
        env = self.sb.root / 'compose/vocechat/.env'
        env.write_text(''.join(line + '\n' for line in env.read_text().splitlines() if not line.startswith('IMAGE_')))
        self.assertEqual(self.sb.run(self.sb.root / 'scripts/lock-images.sh', 'vocechat').returncode, 0)
        self.assertIn('docker pull privoce/vocechat-server:latest', self.sb.calls())

    def test_missing_env_file_is_an_error_not_a_silent_copy_of_the_template(self):
        result = self.sb.run(self.sb.root / 'scripts/lock-images.sh', 'books')
        self.assertNotEqual(result.returncode, 0)
        self.assertIn('bootstrap', result.stderr)
        self.assertFalse((self.sb.root / 'compose/books/.env').exists())


class UpdateTests(unittest.TestCase):
    def setUp(self):
        self.sb = Sandbox(self)
        self.sb.fill_env('media', HOMELAB_GPU='none')

    def update(self, *args, **env):
        env.setdefault('HOMELAB_SKIP_BACKUP', 'true')
        return self.sb.run(self.sb.root / 'scripts/update.sh', *args, **env)

    def test_update_all_only_touches_deployed_projects_and_waits_for_health(self):
        result = self.update(STUB_DEPLOYED='media')
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn('Skipping downloads: not deployed.', result.stdout)
        ups = [line for line in self.sb.calls() if line.startswith('docker compose') and ' up ' in line]
        self.assertEqual(len(ups), 1)
        self.assertIn('--project-name media', ups[0])
        self.assertIn('--wait', ups[0])
        self.assertFalse(any('--project-name downloads' in line for line in self.sb.calls()))

    def test_update_all_with_nothing_deployed_does_nothing(self):
        result = self.update()
        self.assertEqual(result.returncode, 0)
        self.assertIn('No deployed projects', result.stdout)
        self.assertFalse(any(' up ' in line for line in self.sb.calls()))

    @unittest.skipIf(Path('/etc/homelab-restic/env').exists(), 'a real Restic environment file exists on this machine')
    def test_update_refuses_to_run_without_a_backup(self):
        result = self.update(STUB_DEPLOYED='media', HOMELAB_SKIP_BACKUP='false')
        self.assertEqual(result.returncode, 1)
        self.assertIn('Refusing image updates', result.stderr)
        self.assertFalse(any(' up ' in line for line in self.sb.calls()))

    def test_failed_deployment_restores_the_previous_lock_and_redeploys(self):
        old = 'IMAGE_MEDIA_JELLYFIN=jellyfin/jellyfin@sha256:aaaa\n'
        self.sb.write('locks/media.env', old)
        result = self.update('media', STUB_FAIL_UP='1')
        self.assertNotEqual(result.returncode, 0)
        self.assertIn('restoring previous image locks', result.stderr)
        self.assertEqual((self.sb.root / 'locks/media.env').read_text(), old)
        ups = [line for line in self.sb.calls() if line.startswith('docker compose') and ' up ' in line]
        self.assertGreaterEqual(len(ups), 2, 'the rollback must redeploy')

    def test_immich_is_refused(self):
        self.assertEqual(self.update('immich').returncode, 2)


class DoctorTests(unittest.TestCase):
    def setUp(self):
        self.sb = Sandbox(self)

    def doctor(self):
        return self.sb.run(self.sb.root / 'scripts/doctor.sh')

    def test_copyparty_check_looks_at_the_generated_config_not_the_tracked_template(self):
        self.assertIn('REPLACE_WITH_A_LONG_UNIQUE_PASSWORD', (self.sb.root / 'config/copyparty/copyparty.conf').read_text())
        warning = 'Copyparty default password placeholder remains'
        self.assertNotIn(warning, self.doctor().stdout, 'the tracked template must not trigger the warning')
        self.sb.write('appdata/copyparty/config/copyparty.conf', 'admin: REPLACE_WITH_A_LONG_UNIQUE_PASSWORD\n')
        self.assertIn(warning, self.doctor().stdout)
        self.sb.write('appdata/copyparty/config/copyparty.conf', 'admin: a-real-generated-password\n')
        self.assertNotIn(warning, self.doctor().stdout)

    def test_missing_gpu_is_reported_as_normal_not_as_a_warning(self):
        result = self.doctor()
        self.assertEqual(result.returncode, 0, result.stdout)
        self.assertIn('No NVIDIA GPU detected', result.stdout)
        self.assertNotIn('[WARN] NVIDIA', result.stdout)

    def test_maloja_key_store_mismatch_is_flagged(self):
        warning = "Maloja's key store lacks"
        self.sb.fill_env('music', MALOJA_API_KEY='k' * 64)
        self.assertIn(warning, self.doctor().stdout)
        self.sb.write('appdata/maloja/apikeys.yml', 'multi-scrobbler: "' + 'k' * 64 + '"\n')
        self.assertNotIn(warning, self.doctor().stdout)

    def test_missing_beszel_agent_key_is_flagged(self):
        warning = "Beszel's agent has no hub key"
        self.sb.fill_env('beszel')
        self.assertIn(warning, self.doctor().stdout)
        self.sb.write('appdata/beszel/agent-key/hub.pub', 'ssh-ed25519 AAAA beszel-hub\n')
        self.assertNotIn(warning, self.doctor().stdout)

    def test_stale_dockge_root_is_flagged(self):
        self.sb.fill_env('management', HOMELAB_ROOT='/somewhere/else')
        self.assertIn('HOMELAB_ROOT', self.doctor().stdout)
        self.sb.fill_env('management', HOMELAB_ROOT=str(self.sb.root))
        self.assertIn('Dockge HOMELAB_ROOT matches', self.doctor().stdout)


class BeszelRegisterTests(unittest.TestCase):
    def setUp(self):
        self.sb = Sandbox(self)
        self.sb.fill_env('beszel', BESZEL_USER_PASSWORD='correct-horse')
        self.hub = FakeBeszelHub('correct-horse')
        self.addCleanup(self.hub.close)

    def register(self):
        return self.sb.run(self.sb.root / 'scripts/beszel-register.sh', BESZEL_URL=self.hub.url, BESZEL_WAIT=1)

    def test_registers_the_bundled_agent_once(self):
        first = self.register()
        self.assertEqual(first.returncode, 0, first.stderr)
        self.assertEqual(self.hub.created, [('T', {'name': 'homelab', 'host': 'beszel-agent', 'port': '45876', 'users': ['user1']})])
        self.hub.systems.append({'name': 'homelab', 'host': 'beszel-agent'})
        second = self.register()
        self.assertEqual(second.returncode, 0, second.stderr)
        self.assertIn('already registered', second.stdout)
        self.assertEqual(len(self.hub.created), 1)

    def test_a_wrong_password_is_reported_clearly(self):
        self.sb.fill_env('beszel', BESZEL_USER_PASSWORD='something-else')
        result = self.register()
        self.assertNotEqual(result.returncode, 0)
        self.assertIn('Could not sign in', result.stderr)
        self.assertEqual(self.hub.created, [])

    def test_an_unreachable_hub_is_reported(self):
        self.hub.close()
        result = self.register()
        self.assertNotEqual(result.returncode, 0)
        self.assertIn('not answering', result.stderr)

    def test_a_placeholder_password_means_bootstrap_has_not_run(self):
        shutil.copy(self.sb.root / 'compose/beszel/.env.example', self.sb.root / 'compose/beszel/.env')
        result = self.register()
        self.assertNotEqual(result.returncode, 0)
        self.assertIn('bootstrap', result.stderr)


@unittest.skipUnless(shutil.which('openssl'), 'openssl is required by bootstrap.sh')
class BootstrapTests(unittest.TestCase):
    def setUp(self):
        self.sb = Sandbox(self)

    def bootstrap(self):
        result = self.sb.run(self.sb.root / 'scripts/bootstrap.sh')
        self.assertEqual(result.returncode, 0, result.stderr + result.stdout)

    def env(self, project):
        values = {}
        for line in (self.sb.root / f'compose/{project}/.env').read_text().splitlines():
            if '=' in line and not line.startswith('#'):
                key, value = line.split('=', 1)
                values[key] = value
        return values

    def test_generates_values_and_leaves_no_unresolved_placeholders(self):
        self.bootstrap()
        self.assertEqual(self.env('management')['HOMELAB_ROOT'], str(self.sb.root))
        media = self.env('media')
        self.assertTrue(media['PUID'].isdigit() and media['PGID'].isdigit())
        self.assertNotIn(media['TZ'], ('AUTO', ''))
        amphitheatre = self.env('amphitheatre')
        self.assertEqual(len(amphitheatre['SESSION_SECRET']), 64)
        self.assertEqual(len(amphitheatre['LIVEKIT_API_SECRET']), 64)
        self.assertNotIn('REPLACE_WITH_A_LONG_UNIQUE_PASSWORD', (self.sb.root / 'appdata/copyparty/config/copyparty.conf').read_text())
        self.assertTrue((self.sb.root / 'secrets/copyparty-admin-password').exists())
        for env in (self.sb.root / 'compose').glob('*/.env'):
            for line in env.read_text().splitlines():
                if env.parent.name == 'downloads' and 'REPLACE_WITH_' in line:
                    continue  # VPN credentials are the user's to provide
                value = line.split('=', 1)[1] if '=' in line and not line.startswith('#') else ''
                self.assertFalse(value.startswith(('CHANGE_ME_', 'REPLACE_WITH_')) or value == 'AUTO', f'{env}: {line}')

    def test_new_project_directories_are_created(self):
        self.bootstrap()
        for rel in ('seanime', 'maloja', 'multi-scrobbler', 'yamtrack/db', 'yamtrack/redis'):
            self.assertTrue((self.sb.root / 'appdata' / rel).is_dir(), rel)

    def test_silo_and_beszel_secrets_and_directories_are_generated(self):
        self.bootstrap()
        self.assertEqual(len(base64.b64decode(self.env('silo')['SILO_SECRET_KEY'])), 48)
        self.assertGreaterEqual(len(self.env('beszel')['BESZEL_USER_PASSWORD']), 24)
        for rel in ('silo/config', 'silo/transcode', 'silo/download-artifacts', 'dozzle', 'beszel/hub', 'beszel/agent', 'beszel/agent-key'):
            self.assertTrue((self.sb.root / 'appdata' / rel).is_dir(), rel)
        self.assertTrue((self.sb.root / 'data/.beszel').is_dir())

    def test_beszel_keys_are_seeded_correctly_and_never_replaced(self):
        self.bootstrap()
        private = self.sb.root / 'appdata/beszel/hub/id_ed25519'
        public = self.sb.root / 'appdata/beszel/agent-key/hub.pub'
        self.assertEqual(private.stat().st_mode & 0o777, 0o600)
        kind, blob_b64, comment = public.read_text().split()
        self.assertEqual((kind, comment), ('ssh-ed25519', 'beszel-hub'))
        blob = base64.b64decode(blob_b64)
        self.assertEqual(blob[:15], b'\x00\x00\x00\x0bssh-ed25519')
        self.assertEqual(len(blob), 4 + 11 + 4 + 32)
        der = subprocess.run(['openssl', 'pkey', '-in', str(private), '-pubout', '-outform', 'DER'], capture_output=True, check=True).stdout
        self.assertEqual(blob[-32:], der[-32:], 'the public half must belong to the private key')
        before = (private.read_bytes(), public.read_text())
        self.bootstrap()
        self.assertEqual((private.read_bytes(), public.read_text()), before)

    def test_an_existing_hub_key_is_left_alone(self):
        private = self.sb.write('appdata/beszel/hub/id_ed25519', 'hub-generated-key\n')
        self.bootstrap()
        self.assertEqual(private.read_text(), 'hub-generated-key\n')
        self.assertFalse((self.sb.root / 'appdata/beszel/agent-key/hub.pub').exists())

    def test_maloja_key_store_is_seeded_with_the_multi_scrobbler_key(self):
        self.bootstrap()
        key = self.env('music')['MALOJA_API_KEY']
        self.assertEqual(len(key), 64)
        keys = self.sb.root / 'appdata/maloja/apikeys.yml'
        self.assertEqual(keys.read_text(), f'multi-scrobbler: "{key}"\n')
        self.assertEqual(keys.stat().st_mode & 0o777, 0o600)
        self.bootstrap()  # running again must not duplicate or change it
        self.assertEqual(keys.read_text(), f'multi-scrobbler: "{key}"\n')

    def test_existing_maloja_keys_are_kept_and_ours_is_appended(self):
        keys = self.sb.write('appdata/maloja/apikeys.yml', 'default: abc123')  # no trailing newline
        self.bootstrap()
        lines = keys.read_text().splitlines()
        self.assertEqual(lines[0], 'default: abc123')
        self.assertEqual(len(lines), 2)
        self.assertTrue(lines[1].startswith('multi-scrobbler: "'))

    def test_rerun_keeps_secrets_but_refreshes_the_repository_path(self):
        self.bootstrap()
        secret = self.env('amphitheatre')['SESSION_SECRET']
        management = self.sb.root / 'compose/management/.env'
        management.write_text(management.read_text().replace(str(self.sb.root), '/stale/path'))
        self.bootstrap()
        self.assertEqual(self.env('amphitheatre')['SESSION_SECRET'], secret)
        self.assertEqual(self.env('management')['HOMELAB_ROOT'], str(self.sb.root))


if __name__ == '__main__':
    unittest.main()
