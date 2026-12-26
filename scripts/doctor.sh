#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
issues=0; warnings=0
ok(){ printf '  [OK]   %s\n' "$*"; }
warn(){ printf '  [WARN] %s\n' "$*"; ((warnings+=1)); }
fail(){ printf '  [FAIL] %s\n' "$*"; ((issues+=1)); }
printf 'Homelab Doctor\n==============\n'
if [[ "$(uname -s)" == Linux ]]; then ok "Linux host"; else warn "This bundle is designed for Linux; host-specific behavior may differ."; fi
for cmd in docker python3 curl; do
  if command -v "$cmd" >/dev/null 2>&1; then ok "$cmd available"; else fail "$cmd is missing"; fi
done
if command -v restic >/dev/null 2>&1; then ok "restic available"; else warn "restic is not installed; ./homelab backup and update need it (docs/BACKUPS.md)"; fi
docker_ready=false
if command -v docker >/dev/null 2>&1; then
  if docker compose version >/dev/null 2>&1; then ok "Docker Compose v2 available"; else fail "Docker Compose v2 unavailable"; fi
  if docker info >/dev/null 2>&1; then ok "Docker daemon reachable"; docker_ready=true; else fail "Docker daemon not reachable for current user"; fi
fi
if command -v nvidia-smi >/dev/null 2>&1; then
  if gpu="$(nvidia-smi --query-gpu=name,memory.total --format=csv,noheader 2>/dev/null)" && [[ -n "$gpu" ]]; then
    while IFS= read -r line; do printf '  [GPU]  %s\n' "$line"; done <<< "$gpu"
  else warn "nvidia-smi exists but the GPU query failed"; fi
  if [[ "$docker_ready" == true ]]; then
    runtimes="$(docker info --format '{{json .Runtimes}}' 2>/dev/null || true)"
    if [[ "$runtimes" == *nvidia* ]]; then ok "Docker NVIDIA runtime reported (media and tdarr use the GPU overlay)"
    else warn "An NVIDIA GPU is present but Docker reports no NVIDIA runtime; see docs/NVIDIA.md (jellyfin/tdarr will run CPU-only)"; fi
  fi
else
  ok "No NVIDIA GPU detected: jellyfin and tdarr run CPU-only (HOMELAB_GPU=auto)"
fi
if command -v sysctl >/dev/null 2>&1; then
  value="$(sysctl -n vm.max_map_count 2>/dev/null || echo 0)"
  if [[ "$value" =~ ^[0-9]+$ ]] && (( value >= 262144 )); then ok "vm.max_map_count=$value"; else warn "Set vm.max_map_count=262144 for Tube Archivist / Elasticsearch"; fi
fi
if [[ "$(uname -m)" == x86_64 && -r /proc/cpuinfo ]] && ! grep -qw avx /proc/cpuinfo; then
  warn "CPU does not report AVX: MongoDB 8 (Homebrewery) will not start on this host; other projects are unaffected"
fi
if command -v free >/dev/null 2>&1; then free -h | sed -n '1,2p'; fi
if command -v df >/dev/null 2>&1; then df -h "$ROOT" | sed -n '1,2p'; fi
if [[ -f "$ROOT/compose/downloads/.env" ]] && grep -Eq 'REPLACE_WITH_PROVIDER|REPLACE_WITH_PRIVATE_KEY' "$ROOT/compose/downloads/.env"; then warn "VPN provider/credentials still contain placeholders; downloads must not start yet"; fi
for envfile in "$ROOT"/compose/*/.env; do
  [[ -f "$envfile" ]] || continue
  if grep -Eq '^[A-Za-z_][A-Za-z0-9_]*=CHANGE_ME_' "$envfile"; then warn "${envfile#"$ROOT"/} still holds CHANGE_ME_ placeholders; run ./homelab bootstrap"; fi
done
# The tracked template always contains the placeholder; bootstrap replaces it in the live copy under appdata/.
copyparty_conf="$ROOT/appdata/copyparty/config/copyparty.conf"
if [[ -f "$copyparty_conf" ]] && grep -q 'REPLACE_WITH_A_LONG_UNIQUE_PASSWORD' "$copyparty_conf"; then warn "Copyparty default password placeholder remains in appdata/copyparty/config/copyparty.conf; run ./homelab bootstrap"; fi
management_env="$ROOT/compose/management/.env"
if [[ -f "$management_env" ]]; then
  recorded="$(grep -E '^HOMELAB_ROOT=' "$management_env" | tail -n1 | cut -d= -f2- || true)"
  if [[ "$recorded" == "$ROOT" ]]; then ok "Dockge HOMELAB_ROOT matches this checkout"
  else warn "compose/management/.env HOMELAB_ROOT is '${recorded:-unset}', not $ROOT; run ./homelab bootstrap so Dockge bind mounts resolve"; fi
fi
beszel_env="$ROOT/compose/beszel/.env"
if [[ -f "$beszel_env" && ! -s "$ROOT/appdata/beszel/agent-key/hub.pub" ]]; then
  warn "Beszel's agent has no hub key (appdata/beszel/agent-key/hub.pub); run ./homelab bootstrap, or copy the key from the hub's Add system dialog into that file"
fi
music_env="$ROOT/compose/music/.env"
if [[ -f "$music_env" ]]; then
  maloja_key="$(grep -E '^MALOJA_API_KEY=' "$music_env" | tail -n1 | cut -d= -f2- || true)"
  if [[ -n "$maloja_key" && "$maloja_key" != CHANGE_ME_* ]] && ! grep -qF "$maloja_key" "$ROOT/appdata/maloja/apikeys.yml" 2>/dev/null; then
    warn "Maloja's key store lacks the Multi-Scrobbler API key; run ./homelab bootstrap, then ./homelab restart music (or add the key in Maloja's settings)"
  fi
fi
if [[ "$docker_ready" == true ]] && docker compose version >/dev/null 2>&1; then
  if "$ROOT/scripts/validate-compose.sh"; then ok "Compose templates validate"; else fail "One or more Compose templates failed validation"; fi
fi
printf '\nSummary: %d failure(s), %d warning(s).\n' "$issues" "$warnings"
(( issues == 0 ))
