#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

need() { command -v "$1" >/dev/null 2>&1 || { echo "Missing required command: $1" >&2; exit 1; }; }
need python3
need openssl

PUID_VALUE="${SUDO_UID:-$(id -u)}"
PGID_VALUE="${SUDO_GID:-$(id -g)}"

mkdir -p \
  "$ROOT/appdata" "$ROOT/config" "$ROOT/secrets" "$ROOT/locks" \
  "$ROOT/data/media/anime" "$ROOT/data/media/movies" "$ROOT/data/media/tv" "$ROOT/data/media/music" \
  "$ROOT/data/downloads/incomplete" "$ROOT/data/downloads/complete" "$ROOT/data/youtube" \
  "$ROOT/data/books/manga" "$ROOT/data/books/comics" "$ROOT/data/books/ebooks" \
  "$ROOT/data/photos" "$ROOT/data/shared" "$ROOT/data/tdarr-staging" "$ROOT/data/.beszel" \
  "$ROOT/backups/elasticsearch" "$ROOT/backups/staging" "$ROOT/rollback"
chmod 700 "$ROOT/secrets"

# Create persistent directories without changing ownership of existing data.
for d in \
  jellyfin/config jellyfin/cache shoko seerr sonarr radarr prowlarr bazarr qbittorrent \
  tubearchivist/cache tubearchivist/redis tubearchivist/es kavita \
  pingvin-share-x/data pingvin-share-x/images tdarr/server tdarr/configs tdarr/logs tdarr/transcode \
  vaultwarden dockge homepage/config copyparty/config uptime-kuma prometheus grafana n8n ntfy/cache ntfy/config \
  vocechat/data amphitheatre/data amphitheatre/valkey homebrewery/mongo \
  seanime maloja multi-scrobbler yamtrack/db yamtrack/redis \
  silo/config silo/transcode silo/download-artifacts dozzle beszel/hub beszel/agent beszel/agent-key; do
  mkdir -p "$ROOT/appdata/$d"
done
# Maloja and Multi-Scrobbler run as PUID:PGID but do not repair ownership themselves, so when bootstrap runs
# through sudo their (new, empty) directories must be handed to that user.
if [[ "$(id -u)" == 0 ]]; then chown "$PUID_VALUE:$PGID_VALUE" "$ROOT/appdata/maloja" "$ROOT/appdata/multi-scrobbler"; fi

while IFS= read -r -d '' example; do
  target="${example%.example}"
  if [[ ! -e "$target" ]]; then
    cp "$example" "$target"
    chmod 600 "$target"
    echo "Created ${target#"$ROOT"/}"
  fi
done < <(find "$ROOT/compose" -name '.env.example' -print0)

# Copy tracked configuration templates to ignored appdata before applying host-specific values.
for app in homepage copyparty; do
  src="$ROOT/config/$app"
  dst="$ROOT/appdata/$app/config"
  if [[ -d "$src" ]]; then
    while IFS= read -r -d '' template; do
      rel="${template#"$src"/}"
      target="$dst/$rel"
      mkdir -p "$(dirname "$target")"
      [[ -e "$target" ]] || cp "$template" "$target"
    done < <(find "$src" -type f -print0)
  fi
done

python3 - "$ROOT" "$PUID_VALUE" "$PGID_VALUE" <<'PYTHON'
from pathlib import Path
import base64, os, secrets, struct, subprocess, sys
root = Path(sys.argv[1])

def host_timezone():
    try:
        name = Path('/etc/timezone').read_text().strip()
        if name:
            return name
    except OSError:
        pass
    link = os.path.realpath('/etc/localtime')
    if '/zoneinfo/' in link:
        return link.split('/zoneinfo/', 1)[1]
    return 'Etc/UTC'

replacements = {
    'PUID': sys.argv[2], 'PGID': sys.argv[3], 'TZ': host_timezone(),
    'TA_PASSWORD': secrets.token_urlsafe(32),
    'ELASTIC_PASSWORD': secrets.token_urlsafe(32),
    'TDARR_ADMIN_PASSWORD': secrets.token_urlsafe(32),
    'GRAFANA_ADMIN_PASSWORD': secrets.token_urlsafe(32),
    'N8N_ENCRYPTION_KEY': secrets.token_hex(32),
    'SESSION_SECRET': secrets.token_hex(32),
    'LIVEKIT_API_SECRET': secrets.token_hex(32),
    'MALOJA_FORCE_PASSWORD': secrets.token_urlsafe(24),
    'MALOJA_API_KEY': secrets.token_hex(32),
    'YAMTRACK_SECRET': secrets.token_urlsafe(50),
    'SILO_SECRET_KEY': base64.b64encode(secrets.token_bytes(48)).decode(),
    'BESZEL_USER_PASSWORD': secrets.token_urlsafe(24),
}
placeholders = {
    'PUID': 'AUTO', 'PGID': 'AUTO', 'TZ': 'AUTO',
    'TA_PASSWORD': 'CHANGE_ME_TA_PASSWORD',
    'ELASTIC_PASSWORD': 'CHANGE_ME_ELASTIC_PASSWORD',
    'TDARR_ADMIN_PASSWORD': 'CHANGE_ME_TDARR_ADMIN_PASSWORD',
    'GRAFANA_ADMIN_PASSWORD': 'CHANGE_ME_GRAFANA_PASSWORD',
    'N8N_ENCRYPTION_KEY': 'CHANGE_ME_N8N_ENCRYPTION_KEY',
    'SESSION_SECRET': 'CHANGE_ME_SESSION_SECRET',
    'LIVEKIT_API_SECRET': 'CHANGE_ME_LIVEKIT_API_SECRET',
    'MALOJA_FORCE_PASSWORD': 'CHANGE_ME_MALOJA_PASSWORD',
    'MALOJA_API_KEY': 'CHANGE_ME_MALOJA_API_KEY',
    'YAMTRACK_SECRET': 'CHANGE_ME_YAMTRACK_SECRET',
    'SILO_SECRET_KEY': 'CHANGE_ME_SILO_SECRET_KEY',
    'BESZEL_USER_PASSWORD': 'CHANGE_ME_BESZEL_PASSWORD',
}
# Derived values are refreshed on every run so moving the repository cannot leave them stale.
# Dockge mounts the repository at the same absolute path as on the host (see compose/management).
forced = {'HOMELAB_ROOT': str(root)}
for env in (root / 'compose').glob('*/.env'):
    lines = env.read_text().splitlines()
    out = []
    for line in lines:
        if '=' not in line or line.lstrip().startswith('#'):
            out.append(line); continue
        key, value = line.split('=', 1)
        if key in replacements and value == placeholders[key]:
            value = replacements[key]
        if key in ('PUID', 'PGID') and value == 'AUTO':
            value = replacements[key]
        if key in forced:
            value = forced[key]
        out.append(f'{key}={value}')
    if env.parent.name == 'management' and not any(l.startswith('HOMELAB_ROOT=') for l in out):
        out.append(f"HOMELAB_ROOT={forced['HOMELAB_ROOT']}")
    env.write_text('\n'.join(out) + '\n')
    env.chmod(0o600)

# Seed Maloja's API key store with the key Multi-Scrobbler uses, so scrobbling works on first start.
# The store is a flat YAML mapping (name: key); an existing file is only ever appended to. Maloja reads it
# at startup, so a Maloja that is already running needs a restart (./homelab restart music).
music_env = root / 'compose/music/.env'
maloja_keys = root / 'appdata/maloja/apikeys.yml'
if music_env.exists():
    key = next((l.split('=', 1)[1] for l in music_env.read_text().splitlines() if l.startswith('MALOJA_API_KEY=')), '')
    if key and not key.startswith('CHANGE_ME_'):
        existing = maloja_keys.read_text() if maloja_keys.exists() else ''
        if not any(l.split(':', 1)[0].strip() == 'multi-scrobbler' for l in existing.splitlines()):
            maloja_keys.parent.mkdir(parents=True, exist_ok=True)
            separator = '' if not existing or existing.endswith('\n') else '\n'
            maloja_keys.write_text(existing + separator + f'multi-scrobbler: "{key}"\n')
            maloja_keys.chmod(0o600)
            if os.geteuid() == 0:
                os.chown(maloja_keys, int(sys.argv[2]), int(sys.argv[3]))

# Beszel: give the hub an SSH key pair and the agent a copy of the public key, so the hub can reach the bundled
# agent. Only openssl and the standard library are needed. An existing hub key is never replaced.
beszel_env = root / 'compose/beszel/.env'
if beszel_env.exists():
    hub_key = root / 'appdata/beszel/hub/id_ed25519'
    agent_pub = root / 'appdata/beszel/agent-key/hub.pub'
    if not hub_key.exists():
        hub_key.parent.mkdir(parents=True, exist_ok=True)
        agent_pub.parent.mkdir(parents=True, exist_ok=True)
        subprocess.run(['openssl', 'genpkey', '-algorithm', 'ed25519', '-out', str(hub_key)], check=True, stderr=subprocess.DEVNULL)
        hub_key.chmod(0o600)
        der = subprocess.run(['openssl', 'pkey', '-in', str(hub_key), '-pubout', '-outform', 'DER'], check=True, capture_output=True).stdout
        blob = struct.pack('>I', 11) + b'ssh-ed25519' + struct.pack('>I', 32) + der[-32:]
        agent_pub.write_text('ssh-ed25519 ' + base64.b64encode(blob).decode() + ' beszel-hub\n')
    elif not agent_pub.exists():
        print('Note: the Beszel hub already has a key; copy its public key (hub: Add system) into appdata/beszel/agent-key/hub.pub')

# Generate a strong Copyparty admin password once; never overwrite user edits.
config = root / 'appdata/copyparty/config/copyparty.conf'
secret_dir = root / 'secrets'
secret = secret_dir / 'copyparty-admin-password'
if config.exists() and 'REPLACE_WITH_A_LONG_UNIQUE_PASSWORD' in config.read_text():
    password = secrets.token_urlsafe(32)
    config.write_text(config.read_text().replace('REPLACE_WITH_A_LONG_UNIQUE_PASSWORD', password))
    config.chmod(0o600)
    secret.write_text(password + '\n')
    secret.chmod(0o600)
PYTHON

# Shared external networks are created once and are not removed by stack down.
if command -v docker >/dev/null 2>&1 && docker info >/dev/null 2>&1; then
  for network in media downloads youtube books sharing files observability security automation; do
    if ! docker network inspect "$network" >/dev/null 2>&1; then
      docker network create "$network" >/dev/null
      echo "Created Docker network: $network"
    fi
  done
else
  echo "Docker daemon unavailable: generated config and directories only; networks were not created."
fi

echo "Bootstrap complete. Review compose/*/.env and secrets/ before deployment."
