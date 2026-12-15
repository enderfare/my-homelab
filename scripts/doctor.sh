#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
issues=0; warnings=0
ok(){ printf '  [OK]   %s\n' "$*"; }
warn(){ printf '  [WARN] %s\n' "$*"; ((warnings+=1)); }
fail(){ printf '  [FAIL] %s\n' "$*"; ((issues+=1)); }
printf 'Homelab Doctor\n==============\n'
[[ "$(uname -s)" == Linux ]] && ok "Linux host" || warn "This bundle is designed for Linux; host-specific behavior may differ."
for cmd in docker python3 curl; do command -v "$cmd" >/dev/null 2>&1 && ok "$cmd available" || fail "$cmd is missing"; done
if command -v docker >/dev/null 2>&1; then
  docker compose version >/dev/null 2>&1 && ok "Docker Compose v2 available" || fail "Docker Compose v2 unavailable"
  docker info >/dev/null 2>&1 && ok "Docker daemon reachable" || fail "Docker daemon not reachable for current user"
fi
if command -v nvidia-smi >/dev/null 2>&1; then
  nvidia-smi --query-gpu=name,memory.total --format=csv,noheader 2>/dev/null | sed 's/^/  [GPU]  /' || warn "nvidia-smi exists but GPU query failed"
else warn "NVIDIA GPU not detected (GPU features will not work until drivers/toolkit are installed)"; fi
if command -v docker >/dev/null 2>&1 && docker info >/dev/null 2>&1; then
  if docker info --format '{{json .Runtimes}}' 2>/dev/null | grep -q nvidia; then ok "Docker NVIDIA runtime reported"; else warn "Docker does not report an NVIDIA runtime"; fi
fi
if command -v sysctl >/dev/null 2>&1; then
  value="$(sysctl -n vm.max_map_count 2>/dev/null || echo 0)"
  if [[ "$value" =~ ^[0-9]+$ ]] && (( value >= 262144 )); then ok "vm.max_map_count=$value"; else warn "Set vm.max_map_count=262144 for Tube Archivist / Elasticsearch"; fi
fi
if command -v free >/dev/null 2>&1; then free -h | sed -n '1,2p'; fi
if command -v df >/dev/null 2>&1; then df -h "$ROOT" | sed -n '1,2p'; fi
if [[ -f "$ROOT/compose/downloads/.env" ]] && grep -Eq 'REPLACE_WITH_PROVIDER|REPLACE_WITH_PRIVATE_KEY' "$ROOT/compose/downloads/.env"; then warn "VPN provider/credentials still contain placeholders; downloads must not start yet"; fi
if [[ -f "$ROOT/config/copyparty/copyparty.conf" ]] && grep -q 'REPLACE_WITH_A_LONG_UNIQUE_PASSWORD' "$ROOT/config/copyparty/copyparty.conf"; then warn "Copyparty default password placeholder remains"; fi
if command -v docker >/dev/null 2>&1 && docker compose version >/dev/null 2>&1; then
  if "$ROOT/scripts/validate-compose.sh"; then ok "Compose templates validate"; else fail "One or more Compose templates failed validation"; fi
fi
printf '\nSummary: %d failure(s), %d warning(s).\n' "$issues" "$warnings"
(( issues == 0 ))
