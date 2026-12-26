#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
python3 - "$ROOT" <<'PYTHON'
from pathlib import Path
import re, sys
root = Path(sys.argv[1])
print('Homelab deployment plan\n=======================')
for directory in sorted((root / 'compose').iterdir()):
    compose = directory / 'compose.yaml'
    if not compose.is_file():
        continue
    current = None
    services = []
    for line in compose.read_text().splitlines():
        match = re.match(r'^  ([A-Za-z0-9_.-]+):\s*$', line)
        if match:
            current = match.group(1)
            continue
        match = re.match(r'^    image:\s*(.+?)\s*$', line)
        if match and current:
            services.append((current, match.group(1)))
            current = None
    print(f'\n{directory.name}: {len(services)} service(s)')
    for name, image in services:
        print(f'  - {name}: {image}')
immich = root / 'compose/immich/compose.yaml'
if immich.exists():
    print('\nimmich: official upstream bundle installed; use Docker Compose config for full service inventory')
else:
    print('\nimmich: not installed; use ./homelab install-immich')
print('\nNote: this is a static plan; it does not start or modify containers.')
PYTHON
