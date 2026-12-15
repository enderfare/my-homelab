#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DIR="$ROOT/compose/immich"
command -v curl >/dev/null 2>&1 || { echo 'curl is required.' >&2; exit 1; }
command -v python3 >/dev/null 2>&1 || { echo 'python3 is required.' >&2; exit 1; }
mkdir -p "$DIR" "$ROOT/data/photos" "$ROOT/appdata/immich-postgres"
if [[ -e "$DIR/compose.yaml" || -e "$DIR/.env" ]]; then
  echo 'Immich files already exist; refusing to overwrite them.' >&2; exit 1
fi
curl -fL --retry 3 https://github.com/immich-app/immich/releases/latest/download/docker-compose.yml -o "$DIR/compose.yaml"
curl -fL --retry 3 https://github.com/immich-app/immich/releases/latest/download/example.env -o "$DIR/.env"
python3 - "$DIR/.env" "$ROOT" <<'PYTHON'
from pathlib import Path
import secrets, sys
p=Path(sys.argv[1]); root=Path(sys.argv[2])
compose=p.with_name('compose.yaml')
if compose.exists():
    text=compose.read_text()
    # The upstream bundle may publish 2283 on every host interface. Restrict it by default.
    text=text.replace('"2283:2283"', '"${IMMICH_BIND_IP:-127.0.0.1}:2283:2283"')
    text=text.replace("'2283:2283'", "'${IMMICH_BIND_IP:-127.0.0.1}:2283:2283'")
    compose.write_text(text)
lines=p.read_text().splitlines(); values={
 'UPLOAD_LOCATION':str(root/'data/photos'),
 'DB_DATA_LOCATION':str(root/'appdata/immich-postgres'),
 'TZ':'Europe/Madrid',
 'DB_PASSWORD':secrets.token_urlsafe(36),
}
seen=set(); out=[]
for line in lines:
    key=line.split('=',1)[0].lstrip('# ').strip() if '=' in line else None
    if key in values:
        if key not in seen: out.append(f'{key}={values[key]}'); seen.add(key)
    else: out.append(line)
for k,v in values.items():
    if k not in seen: out.append(f'{k}={v}')
p.write_text('\n'.join(out)+'\n'); p.chmod(0o600)
PYTHON
echo 'Official Immich Compose and environment files downloaded. Review them before starting: ./homelab config immich'
