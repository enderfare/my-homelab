#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SOURCE="$ROOT/sources/homebrewery"
REVISION="4349c2cce4f44de77906cdc3eb3f0b5f75791768"
command -v git >/dev/null 2>&1 || { echo 'Git is required to fetch Homebrewery source.' >&2; exit 1; }
command -v python3 >/dev/null 2>&1 || { echo 'Python 3 is required.' >&2; exit 1; }

if [[ ! -d "$SOURCE/.git" ]]; then
  if [[ -n "$(find "$SOURCE" -mindepth 1 -maxdepth 1 ! -name .gitkeep -print -quit 2>/dev/null)" ]]; then
    echo "Refusing to overwrite non-empty source directory: $SOURCE" >&2
    exit 1
  fi
  # Initialise in place (keeps the tracked .gitkeep) and fetch only the pinned commit, not the whole history.
  mkdir -p "$SOURCE"
  git -C "$SOURCE" init -q
  git -C "$SOURCE" remote add origin https://github.com/naturalcrit/homebrewery.git
fi

git -C "$SOURCE" fetch --depth 1 origin "$REVISION"
git -C "$SOURCE" checkout --detach "$REVISION"
mkdir -p "$SOURCE/config" "$ROOT/secrets"
# The published host port comes from HOMEBREWERY_PORT (default 8001); Homebrewery's `host` setting must match it.
PORT=""
if [[ -f "$ROOT/compose/homebrewery/.env" ]]; then PORT="$(grep -E '^HOMEBREWERY_PORT=' "$ROOT/compose/homebrewery/.env" | tail -n1 | cut -d= -f2- || true)"; fi
[[ "$PORT" =~ ^[0-9]+$ ]] || PORT=8001
python3 - "$SOURCE/config/docker.json" "$ROOT/secrets/homebrewery-secret" "$PORT" <<'PYTHON'
from pathlib import Path
import json, secrets, sys
config_path = Path(sys.argv[1])
secret_path = Path(sys.argv[2])
port = sys.argv[3]
if config_path.exists():
    try:
        config = json.loads(config_path.read_text())
    except Exception:
        config = {}
    secret = config.get('secret') or secrets.token_urlsafe(48)
else:
    secret = secrets.token_urlsafe(48)
config = {
    'host': f'localhost:{port}',
    'naturalcrit_url': 'local.naturalcrit.com:8010',
    'secret': secret,
    'web_port': 8000,
    'mongodb_uri': 'mongodb://mongodb:27017/homebrewery',
}
config_path.write_text(json.dumps(config, indent=2) + '\n')
config_path.chmod(0o600)
secret_path.write_text(secret + '\n')
secret_path.chmod(0o600)
PYTHON

echo "Homebrewery source installed at pinned revision $REVISION."
echo 'Next: ./homelab bootstrap && ./homelab up homebrewery'
