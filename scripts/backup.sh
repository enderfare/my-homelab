#!/usr/bin/env bash
set -Eeuo pipefail
umask 077
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
STAMP="$(date -u +%Y%m%dT%H%M%SZ)"
STAGE="$ROOT/backups/staging/$STAMP"
ENV_FILE="${RESTIC_ENV_FILE:-$ROOT/.restic-env}"
[[ -f "$ENV_FILE" ]] || ENV_FILE=/etc/homelab-restic/env
[[ -f "$ENV_FILE" ]] || { echo "Create a Restic environment file; see docs/BACKUPS.md" >&2; exit 1; }
# shellcheck disable=SC1090
set -a; source "$ENV_FILE"; set +a
command -v restic >/dev/null 2>&1 || { echo 'Restic is not installed.' >&2; exit 1; }
command -v docker >/dev/null 2>&1 || { echo 'Docker CLI is required for application-aware backups.' >&2; exit 1; }
[[ -n "${RESTIC_REPOSITORY:-}" && -n "${RESTIC_PASSWORD_FILE:-}" && -f "$RESTIC_PASSWORD_FILE" ]] || { echo 'RESTIC_REPOSITORY and RESTIC_PASSWORD_FILE must be set.' >&2; exit 1; }
mkdir -p "$STAGE" "$ROOT/backups/elasticsearch"
STOPPED=()
notify() {
  local message="$1"
  if [[ -n "${NTFY_URL:-}" && -n "${NTFY_TOPIC:-}" ]] && command -v curl >/dev/null 2>&1; then
    local args=(-fsS -d "$message")
    [[ -z "${NTFY_TOKEN:-}" ]] || args+=(-H "Authorization: Bearer $NTFY_TOKEN")
    curl "${args[@]}" "${NTFY_URL%/}/$NTFY_TOPIC" >/dev/null || true
  fi
}
cleanup() {
  local id
  for ((i=${#STOPPED[@]}-1; i>=0; i--)); do
    id="${STOPPED[$i]}"
    docker start "$id" >/dev/null 2>&1 || true
  done
  rm -rf "$STAGE"
}
on_error() { local status=$?; notify "Homelab backup FAILED at $STAMP (exit $status)"; return "$status"; }
trap cleanup EXIT
trap on_error ERR

# Export Immich PostgreSQL with pg_dumpall before quiescing all Compose containers.
if [[ -f "$ROOT/compose/immich/compose.yaml" && -f "$ROOT/compose/immich/.env" ]]; then
  if docker compose --project-name immich --env-file "$ROOT/compose/immich/.env" -f "$ROOT/compose/immich/compose.yaml" ps --status running -q database 2>/dev/null | grep -q .; then
    docker compose --project-name immich --env-file "$ROOT/compose/immich/.env" -f "$ROOT/compose/immich/compose.yaml" exec -T database sh -c 'pg_dumpall -c -U "$POSTGRES_USER"' > "$STAGE/immich-postgres.sql"
  fi
fi

# Snapshot Tube Archivist Elasticsearch through its authenticated snapshot API.
if docker inspect archivist-es >/dev/null 2>&1 && [[ "$(docker inspect -f '{{.State.Running}}' archivist-es)" == true ]]; then
  YT_ENV="$ROOT/compose/youtube/.env"
  [[ -f "$YT_ENV" ]] || { echo 'Tube Archivist is running but compose/youtube/.env is missing.' >&2; exit 1; }
  ELASTIC_PASSWORD="$(python3 - "$YT_ENV" <<'PYTHON'
from pathlib import Path
import sys
for line in Path(sys.argv[1]).read_text().splitlines():
    if line.startswith('ELASTIC_PASSWORD='):
        print(line.split('=',1)[1]); break
PYTHON
)"
  [[ -n "$ELASTIC_PASSWORD" ]] || { echo 'ELASTIC_PASSWORD is empty; cannot snapshot Elasticsearch.' >&2; exit 1; }
  ES_IP="$(docker inspect -f '{{with index .NetworkSettings.Networks "youtube"}}{{.IPAddress}}{{end}}' archivist-es)"
  [[ -n "$ES_IP" ]] || { echo 'Could not discover Elasticsearch IP on the youtube network.' >&2; exit 1; }
  curl -fsS --user "elastic:$ELASTIC_PASSWORD" -X PUT "http://$ES_IP:9200/_snapshot/homelab" \
    -H 'Content-Type: application/json' \
    -d '{"type":"fs","settings":{"location":"/snapshots","compress":true}}' >/dev/null
  SNAPSHOT_NAME="homelab-$STAMP"
  curl -fsS --user "elastic:$ELASTIC_PASSWORD" -X PUT "http://$ES_IP:9200/_snapshot/homelab/$SNAPSHOT_NAME?wait_for_completion=true" \
    -H 'Content-Type: application/json' \
    -d '{"indices":"*","ignore_unavailable":true,"include_global_state":true}' > "$STAGE/elasticsearch-snapshot-result.json"
  python3 - "$STAGE/elasticsearch-snapshot-result.json" <<'PYTHON'
import json, sys
result=json.load(open(sys.argv[1], encoding='utf-8'))
snapshot=result.get('snapshot', {})
if snapshot.get('state') != 'SUCCESS' or snapshot.get('shards', {}).get('failed', 0) != 0:
    raise SystemExit('Elasticsearch snapshot did not complete successfully')
PYTHON
fi

# Stop known Compose project containers (works for both CLI and Dockge-created projects).
# This briefly interrupts homelab services but makes file-level appdata copies consistent.
PROJECTS=(media downloads youtube books immich file-sharing file-server tdarr security management monitoring automation vocechat amphitheatre homebrewery)
for project in "${PROJECTS[@]}"; do
  while IFS= read -r id; do
    [[ -n "$id" ]] || continue
    docker stop -t 30 "$id" >/dev/null
    STOPPED+=("$id")
  done < <(docker ps -q --filter "label=com.docker.compose.project=$project")
done

paths=("$ROOT/compose" "$ROOT/config" "$ROOT/appdata" "$ROOT/locks" "$ROOT/secrets" "$ROOT/scripts" "$ROOT/docs" "$ROOT/systemd" "$ROOT/tests" "$ROOT/.github" "$ROOT/homelab" "$STAGE" "$ROOT/backups/elasticsearch")
for f in README.md CHANGELOG.md LICENSE LICENSE-NOTICE.md SECURITY.md CONTRIBUTING.md CODE_OF_CONDUCT.md .gitignore .gitattributes .editorconfig; do
  [[ ! -f "$ROOT/$f" ]] || paths+=("$ROOT/$f")
done
[[ ! -f "$ROOT/.restic-env" ]] || paths+=("$ROOT/.restic-env")
exclude=(--exclude "$ROOT/appdata/immich-postgres" --exclude "$ROOT/appdata/tubearchivist/es" --exclude "$ROOT/.git")
for p in "$ROOT/data/photos" "$ROOT/data/books" "$ROOT/data/shared"; do [[ -d "$p" ]] && paths+=("$p"); done
if [[ "${BACKUP_INCLUDE_LARGE_MEDIA:-false}" == true ]]; then
  for p in "$ROOT/data/media" "$ROOT/data/youtube"; do [[ -d "$p" ]] && paths+=("$p"); done
fi
restic backup "${exclude[@]}" "${paths[@]}" --tag homelab --tag "$STAMP"
restic forget --keep-daily "${KEEP_DAILY:-7}" --keep-weekly "${KEEP_WEEKLY:-4}" --keep-monthly "${KEEP_MONTHLY:-6}" --prune
restic check
notify "Homelab backup completed: $STAMP"
echo "Backup completed: $STAMP"
