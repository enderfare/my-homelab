#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TARGET="${1:-all}"
STAMP="$(date -u +%Y%m%dT%H%M%SZ)"
mkdir -p "$ROOT/rollback/$STAMP"

if [[ "$TARGET" == immich ]]; then
  echo 'Immich is excluded from digest-managed updates because its official upstream Compose bundle is installed separately.' >&2
  echo 'Follow the official Immich upgrade procedure after taking an application-aware backup.' >&2
  exit 2
fi

projects=()
if [[ "$TARGET" == all ]]; then
  for d in "$ROOT"/compose/*; do
    [[ -f "$d/compose.yaml" ]] || continue
    [[ "${d##*/}" == immich ]] && { echo 'Skipping Immich; upgrade it using the official procedure.'; continue; }
    projects+=("${d##*/}")
  done
else
  projects=("$TARGET")
fi

for p in "${projects[@]}"; do
  [[ -f "$ROOT/compose/$p/compose.yaml" ]] || { echo "Unknown project: $p" >&2; exit 2; }
  lock="$ROOT/locks/$p.env"
  if [[ -f "$lock" ]]; then cp -p "$lock" "$ROOT/rollback/$STAMP/$p.env"; else touch "$ROOT/rollback/$STAMP/$p.unlocked"; fi
done

if [[ -f "$ROOT/.restic-env" || -f /etc/homelab-restic/env ]]; then
  "$ROOT/scripts/backup.sh"
elif [[ "${HOMELAB_SKIP_BACKUP:-false}" == true ]]; then
  echo 'WARNING: proceeding without a Restic backup because HOMELAB_SKIP_BACKUP=true.' >&2
else
  echo 'Refusing image updates without a configured Restic backup. Configure docs/BACKUPS.md or explicitly set HOMELAB_SKIP_BACKUP=true.' >&2
  exit 1
fi

rollback() {
  local status=$?
  echo 'Update failed; restoring previous image locks and redeploying previous images.' >&2
  for p in "${projects[@]}"; do
    [[ ! -f "$ROOT/rollback/$STAMP/$p.env" ]] || cp -p "$ROOT/rollback/$STAMP/$p.env" "$ROOT/locks/$p.env"
    [[ ! -f "$ROOT/rollback/$STAMP/$p.unlocked" ]] || rm -f "$ROOT/locks/$p.env"
    "$ROOT/scripts/stack" up "$p" || true
  done
  return "$status"
}
trap rollback ERR
for p in "${projects[@]}"; do
  rm -f "$ROOT/locks/$p.env"
  "$ROOT/scripts/lock-images.sh" "$p"
  "$ROOT/scripts/stack" up "$p"
done
trap - ERR
echo "Update completed. Previous digest locks saved under rollback/$STAMP."
