#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENV_FILE="${NTFY_ENV_FILE:-$ROOT/compose/automation/.env}"
[[ -f "$ENV_FILE" ]] || { echo 'ntfy env file not found.' >&2; exit 1; }
set -a
# shellcheck source=/dev/null
source "$ENV_FILE"
set +a
: "${NTFY_URL:=http://127.0.0.1:8088}"
: "${NTFY_TOPIC:?Set NTFY_TOPIC in compose/automation/.env}"
message="${*:-Homelab notification}"
args=(-fsS -d "$message")
[[ -z "${NTFY_TOKEN:-}" ]] || args+=(-H "Authorization: Bearer $NTFY_TOKEN")
curl "${args[@]}" "${NTFY_URL%/}/$NTFY_TOPIC"
