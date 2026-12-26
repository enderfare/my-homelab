#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENV_FILE="${RESTIC_ENV_FILE:-$ROOT/.restic-env}"
[[ -f "$ENV_FILE" ]] || ENV_FILE=/etc/homelab-restic/env
[[ -f "$ENV_FILE" ]] || { echo 'Restic environment file not found; see docs/BACKUPS.md' >&2; exit 1; }
set -a
# shellcheck source=/dev/null
source "$ENV_FILE"
set +a
command -v restic >/dev/null 2>&1 || { echo 'Restic is not installed.' >&2; exit 1; }
if [[ -z "${1:-}" ]]; then
  restic snapshots
  read -r -p 'Snapshot ID to restore (or latest): ' SNAPSHOT
else SNAPSHOT="$1"; fi
TARGET="${2:-$ROOT/restore-staging/$(date -u +%Y%m%dT%H%M%SZ)}"
mkdir -p "$TARGET"
echo "Restoring snapshot $SNAPSHOT into $TARGET (existing files may be overwritten)."
read -r -p 'Continue? [y/N] ' answer
[[ "$answer" =~ ^[Yy]$ ]] || exit 0
restic restore "$SNAPSHOT" --target "$TARGET"
echo "Restore extracted to $TARGET. Review it and follow docs/RESTORE.md before replacing live data."
