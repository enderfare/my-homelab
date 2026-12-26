#!/usr/bin/env bash
set -Eeuo pipefail
umask 077
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=scripts/projects.sh
source "$ROOT/scripts/projects.sh"
STAMP="$(date -u +%Y%m%dT%H%M%SZ)"
STAGE="$ROOT/backups/staging/$STAMP"
ENV_FILE="${RESTIC_ENV_FILE:-$ROOT/.restic-env}"
[[ -f "$ENV_FILE" ]] || ENV_FILE=/etc/homelab-restic/env
[[ -f "$ENV_FILE" ]] || { echo "Create a Restic environment file; see docs/BACKUPS.md" >&2; exit 1; }
set -a
# shellcheck source=/dev/null
source "$ENV_FILE"
set +a
command -v restic >/dev/null 2>&1 || { echo 'Restic is not installed.' >&2; exit 1; }
command -v docker >/dev/null 2>&1 || { echo 'Docker CLI is required for application-aware backups.' >&2; exit 1; }
[[ -n "${RESTIC_REPOSITORY:-}" && -n "${RESTIC_PASSWORD_FILE:-}" && -f "$RESTIC_PASSWORD_FILE" ]] || { echo 'RESTIC_REPOSITORY and RESTIC_PASSWORD_FILE must be set.' >&2; exit 1; }
mkdir -p "$STAGE" "$ROOT/backups/elasticsearch"
STOPPED=()
RESTART_FAILED=0
notify() {
  local message="$1"
  if [[ -n "${NTFY_URL:-}" && -n "${NTFY_TOPIC:-}" ]] && command -v curl >/dev/null 2>&1; then
    # Retry briefly: ntfy may itself have just been restarted by this script.
    local args=(-fsS --retry 3 --retry-delay 2 --retry-connrefused -d "$message")
    [[ -z "${NTFY_TOKEN:-}" ]] || args+=(-H "Authorization: Bearer $NTFY_TOKEN")
    curl "${args[@]}" "${NTFY_URL%/}/$NTFY_TOPIC" >/dev/null || true
  fi
}
# Start every container this script stopped (newest-stopped first). Safe to call twice.
restart_stopped() {
  local i id
  for ((i=${#STOPPED[@]}-1; i>=0; i--)); do
    id="${STOPPED[$i]}"
    if ! docker start "$id" >/dev/null 2>&1; then
      echo "WARNING: could not restart container $id" >&2
      RESTART_FAILED=$((RESTART_FAILED + 1))
    fi
  done
  STOPPED=()
}
cleanup() { restart_stopped; rm -rf "$STAGE"; }
# Bring services back before reporting, so a local ntfy container can deliver the failure notice.
on_error() { local status=$?; restart_stopped; notify "Homelab backup FAILED at $STAMP (exit $status)"; return "$status"; }
trap cleanup EXIT
trap on_error ERR

# Export Immich PostgreSQL with pg_dumpall before quiescing all Compose containers.
if [[ -f "$ROOT/compose/immich/compose.yaml" && -f "$ROOT/compose/immich/.env" ]]; then
  immich=(docker compose --project-name immich --env-file "$ROOT/compose/immich/.env" -f "$ROOT/compose/immich/compose.yaml")
  if [[ -n "$("${immich[@]}" ps --status running -q database 2>/dev/null)" ]]; then
    # $POSTGRES_USER is expanded by the shell inside the container, not here.
    # shellcheck disable=SC2016
    "${immich[@]}" exec -T database sh -c 'pg_dumpall -c -U "$POSTGRES_USER"' > "$STAGE/immich-postgres.sql"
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
  # Retention: keep only the newest KEEP_ES_SNAPSHOTS snapshots (default 3) so backups/elasticsearch cannot grow forever.
  KEEP_ES="${KEEP_ES_SNAPSHOTS:-3}"
  if [[ "$KEEP_ES" =~ ^[0-9]+$ ]] && (( KEEP_ES >= 1 )); then
    while IFS= read -r old; do
      [[ -n "$old" ]] || continue
      curl -fsS --user "elastic:$ELASTIC_PASSWORD" -X DELETE "http://$ES_IP:9200/_snapshot/homelab/$old" >/dev/null \
        || echo "WARNING: could not delete old Elasticsearch snapshot $old" >&2
    done < <(curl -fsS --user "elastic:$ELASTIC_PASSWORD" "http://$ES_IP:9200/_snapshot/homelab/_all" 2>/dev/null | python3 -c '
import json, sys
keep = int(sys.argv[1])
try:
    snaps = json.load(sys.stdin).get("snapshots", [])
except ValueError:
    snaps = []
snaps = sorted((s for s in snaps if str(s.get("snapshot", "")).startswith("homelab-")), key=lambda s: s.get("start_time_in_millis", 0))
for s in snaps[:-keep]:
    print(s["snapshot"])
' "$KEEP_ES")
  fi
fi

# Stop known Compose project containers (works for both CLI and Dockge-created projects).
# This briefly interrupts homelab services but makes file-level appdata copies consistent.
# Each ID is recorded before it is stopped so a failed stop is still followed by a restart.
for project in "${PROJECTS[@]}"; do
  while IFS= read -r id; do
    [[ -n "$id" ]] || continue
    STOPPED+=("$id")
    # Honour the container's own stop timeout (Silo needs time to shut its database down), never less than 30 s.
    timeout="$(docker inspect -f '{{if .Config.StopTimeout}}{{.Config.StopTimeout}}{{end}}' "$id" 2>/dev/null || true)"
    if [[ ! "$timeout" =~ ^[0-9]+$ ]] || (( timeout < 30 )); then timeout=30; fi
    docker stop -t "$timeout" "$id" >/dev/null
  done < <(docker ps -q --filter "label=com.docker.compose.project=$project")
done

paths=("$ROOT/compose" "$ROOT/config" "$ROOT/appdata" "$ROOT/locks" "$ROOT/secrets" "$ROOT/scripts" "$ROOT/docs" "$ROOT/systemd" "$ROOT/tests" "$ROOT/.github" "$ROOT/homelab" "$STAGE" "$ROOT/backups/elasticsearch")
for f in README.md CHANGELOG.md LICENSE LICENSE-NOTICE.md SECURITY.md CONTRIBUTING.md CODE_OF_CONDUCT.md .gitignore .gitattributes .editorconfig; do
  [[ ! -f "$ROOT/$f" ]] || paths+=("$ROOT/$f")
done
[[ ! -f "$ROOT/.restic-env" ]] || paths+=("$ROOT/.restic-env")
# Raw database directories are replaced by their native dumps/snapshots; transcode and image caches are rebuildable.
exclude=(--exclude "$ROOT/appdata/immich-postgres" --exclude "$ROOT/appdata/tubearchivist/es" --exclude "$ROOT/.git"
         --exclude "$ROOT/appdata/tdarr/transcode" --exclude "$ROOT/appdata/jellyfin/cache"
         --exclude "$ROOT/appdata/silo/transcode" --exclude "$ROOT/appdata/silo/download-artifacts")
for p in "$ROOT/data/photos" "$ROOT/data/books" "$ROOT/data/shared"; do [[ -d "$p" ]] && paths+=("$p"); done
if [[ "${BACKUP_INCLUDE_LARGE_MEDIA:-false}" == true ]]; then
  for p in "$ROOT/data/media" "$ROOT/data/youtube"; do [[ -d "$p" ]] && paths+=("$p"); done
fi
restic backup "${exclude[@]}" "${paths[@]}" --tag homelab --tag "$STAMP"
# The files are copied: bring services back now instead of keeping them down for prune and check.
restart_stopped
restic forget --keep-daily "${KEEP_DAILY:-7}" --keep-weekly "${KEEP_WEEKLY:-4}" --keep-monthly "${KEEP_MONTHLY:-6}" --prune
restic check
summary="Homelab backup completed: $STAMP"
if (( RESTART_FAILED > 0 )); then summary="$summary (WARNING: $RESTART_FAILED container(s) did not restart; check ./homelab status all)"; fi
notify "$summary"
echo "$summary"
