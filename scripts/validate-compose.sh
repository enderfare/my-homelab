#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
command -v docker >/dev/null 2>&1 || { echo "Docker CLI is required." >&2; exit 1; }
docker compose version >/dev/null 2>&1 || { echo "Docker Compose v2 is required." >&2; exit 1; }
failed=0
for dir in "$ROOT"/compose/*; do
  [[ -d "$dir" ]] || continue
  file="$dir/compose.yaml"
  [[ -f "$file" ]] || continue
  envfile="$dir/.env"
  [[ -f "$envfile" ]] || envfile="$dir/.env.example"
  echo "Validating ${dir##*/}..."
  if ! docker compose --project-name "homelab-${dir##*/}" --env-file "$envfile" -f "$file" config --quiet; then
    failed=1
  fi
  # Optional overlays (for example compose.nvidia.yaml) must also merge cleanly with the base file.
  for overlay in "$dir"/compose.*.yaml; do
    [[ -f "$overlay" ]] || continue
    echo "Validating ${dir##*/} + ${overlay##*/}..."
    if ! docker compose --project-name "homelab-${dir##*/}" --env-file "$envfile" -f "$file" -f "$overlay" config --quiet; then
      failed=1
    fi
  done
done
if [[ -f "$ROOT/compose/immich/compose.yaml" ]]; then
  envfile="$ROOT/compose/immich/.env"; [[ -f "$envfile" ]] || envfile="$ROOT/compose/immich/.env.example"
  echo "Validating Immich..."
  docker compose --project-name homelab-immich --env-file "$envfile" -f "$ROOT/compose/immich/compose.yaml" config --quiet || failed=1
fi
(( failed == 0 )) || { echo "Compose validation failed." >&2; exit 1; }
echo "All available Compose projects passed configuration validation."
