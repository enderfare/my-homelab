#!/usr/bin/env bash
# Add the bundled Beszel agent to the running hub. Safe to repeat: it does nothing if the agent is already known.
# It uses the hub's REST API with the administrator from compose/beszel/.env; the same thing as "Add system" in the UI.
set -Eeuo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENV_FILE="$ROOT/compose/beszel/.env"
[[ -f "$ENV_FILE" ]] || { echo "Missing compose/beszel/.env; run ./homelab bootstrap first." >&2; exit 1; }
command -v python3 >/dev/null 2>&1 || { echo 'python3 is required.' >&2; exit 1; }
python3 - "$ENV_FILE" <<'PYTHON'
import json, os, sys, time, urllib.error, urllib.request

env = {}
for line in open(sys.argv[1], encoding='utf-8').read().splitlines():
    line = line.strip()
    if line and not line.startswith('#') and '=' in line:
        key, value = line.split('=', 1)
        env[key.strip()] = value.strip().strip('"').strip("'")
host = env.get('HOST_BIND_IP', '127.0.0.1')
if host in ('', '0.0.0.0'):
    host = '127.0.0.1'
base = os.environ.get('BESZEL_URL') or f"http://{host}:{env.get('BESZEL_PORT', '8090')}"
email = env.get('BESZEL_USER_EMAIL', 'admin@homelab.local')
password = env.get('BESZEL_USER_PASSWORD', '')
if not password or password.startswith('CHANGE_ME_'):
    sys.exit('BESZEL_USER_PASSWORD is not set; run ./homelab bootstrap first.')


def call(method, path, body=None, token=None):
    request = urllib.request.Request(base + path, method=method, data=None if body is None else json.dumps(body).encode())
    request.add_header('Content-Type', 'application/json')
    if token:
        request.add_header('Authorization', token)
    with urllib.request.urlopen(request, timeout=10) as response:
        return json.load(response)


for _ in range(int(os.environ.get('BESZEL_WAIT', '30'))):
    try:
        call('GET', '/api/health')
        break
    except (urllib.error.URLError, OSError, ValueError):
        time.sleep(2)
else:
    sys.exit(f'The Beszel hub is not answering at {base}. Start it with ./homelab up beszel.')

try:
    auth = call('POST', '/api/collections/users/auth-with-password', {'identity': email, 'password': password})
except urllib.error.HTTPError as error:
    sys.exit(f'Could not sign in to Beszel as {email} (HTTP {error.code}). If you changed the password in the hub, update compose/beszel/.env.')
token, user = auth['token'], auth['record']['id']
systems = call('GET', '/api/collections/systems/records?perPage=200', token=token)['items']
if any(system.get('host') == 'beszel-agent' for system in systems):
    print('The bundled Beszel agent is already registered.')
else:
    call('POST', '/api/collections/systems/records', {'name': 'homelab', 'host': 'beszel-agent', 'port': '45876', 'users': [user]}, token)
    print('Registered the bundled Beszel agent as "homelab".')
PYTHON
