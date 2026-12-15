#!/usr/bin/env bash
set -Eeuo pipefail
umask 077
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TARGET="${1:-all}"
command -v docker >/dev/null 2>&1 || { echo 'Docker CLI required.' >&2; exit 1; }
docker info >/dev/null 2>&1 || { echo 'Docker daemon unavailable.' >&2; exit 1; }

lock_one() {
  local stack="$1" file="$ROOT/compose/$1/compose.yaml" dir="$ROOT/compose/$1" out="$ROOT/locks/$1.env"
  [[ -f "$file" ]] || { echo "Skipping $stack: no Compose file."; return 0; }
  [[ -f "$dir/.env" ]] || cp "$dir/.env.example" "$dir/.env"
  chmod 600 "$dir/.env"
  python3 - "$file" "$stack" "$ROOT" <<'PYTHON'
from pathlib import Path
import re, subprocess, sys
f=Path(sys.argv[1]); project=sys.argv[2]; root=Path(sys.argv[3])
text=f.read_text()
items=[]
for line in text.splitlines():
    m=re.search(r'image:\s*\$\{(IMAGE_[A-Z0-9_]+):-([^}]+)\}', line)
    if m: items.append((m.group(1), m.group(2)))
if not items:
    print(f'{project}: no lockable images found'); raise SystemExit(0)
out=[]
for variable, ref in items:
    print(f'Pulling {ref}')
    subprocess.run(['docker','pull',ref],check=True)
    digest=subprocess.check_output(['docker','image','inspect','--format','{{index .RepoDigests 0}}',ref],text=True).strip()
    if '@sha256:' not in digest: raise SystemExit(f'No immutable digest returned for {ref}')
    out.append(f'{variable}={digest}')
lock=root/'locks'/f'{project}.env'; lock.parent.mkdir(parents=True,exist_ok=True)
lock.write_text('\n'.join(out)+'\n'); lock.chmod(0o600)
print(f'Wrote {lock.relative_to(root)}')
PYTHON
}
if [[ "$TARGET" == all ]]; then
  for d in "$ROOT"/compose/*; do [[ -f "$d/compose.yaml" ]] || continue; lock_one "${d##*/}"; done
else lock_one "$TARGET"; fi
