#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=scripts/projects.sh
source "$ROOT/scripts/projects.sh"
DESCRIPTIONS=(
  "Jellyfin + Shoko + Seerr. Shokofin is installed as a Jellyfin plugin."
  "Sonarr, Radarr, Prowlarr, Bazarr, Gluetun and qBittorrent. VPN credentials are mandatory before starting."
  "Seanime anime media server with AniList integration. Unofficial community image; the anime library is mounted read-only."
  "Silo media server for films, series, audiobooks, ebooks, podcasts and manga, with Jellyfin-compatible apps. Pre-release upstream; all-in-one image with its own database."
  "Maloja scrobble database (maintenance mode upstream) plus Multi-Scrobbler (Jellyfin, Spotify and more feed it). Bootstrap seeds the shared API key."
  "Yamtrack tracker for anime, manga, movies, shows, games and books, with Redis. Sign-ups stay open until you create your account."
  "Tube Archivist, Redis and Elasticsearch. Requires vm.max_map_count=262144 and sufficient RAM."
  "Kavita for manga, comics and ebooks."
  "Immich photos and videos; downloads the official upstream Compose bundle during installation."
  "Pingvin Share X for temporary file-sharing links; public sharing needs a correctly configured HTTPS URL."
  "Copyparty web file server. Bootstrap generates a random admin password stored under secrets/."
  "Tdarr media health checks/transcoding. NVIDIA GPU is optional (auto-detected); use staging and test files before promotion."
  "Vaultwarden password manager. Private HTTPS access is required; signups are disabled by default."
  "Dockge and Homepage. Dockge has Docker-socket control; keep it private."
  "Uptime Kuma, Prometheus, Grafana, Node Exporter, cAdvisor and optional NVIDIA DCGM metrics."
  "Dozzle live Docker log viewer. It reads logs through a restricted socket proxy on a private network; keep it private or enable its login."
  "Beszel host and container statistics with alerts. Its agent reads Docker through a restricted socket proxy on a private network."
  "n8n workflows and ntfy notifications. Protect the encryption key and notification policies."
  "VoceChat lightweight persistent private chat; free community edition is limited to 20 members."
  "Amphitheatre temporary rooms with text, voice, camera and screen sharing; LAN-first deployment."
  "The Homebrewery D&D document editor; fetches pinned upstream source and builds a local image with MongoDB."
)
if [[ ! -t 0 ]]; then echo "Run this wizard in an interactive terminal." >&2; exit 2; fi
command -v docker >/dev/null 2>&1 || { echo "Install Docker Engine first." >&2; exit 1; }
docker compose version >/dev/null 2>&1 || { echo "Docker Compose v2 is required." >&2; exit 1; }

echo '===================================================='
echo '            HOMELAB STARTER KIT v2'
echo '===================================================='
echo "Host: $(hostname) | Kernel: $(uname -r) | Arch: $(uname -m)"
if command -v nvidia-smi >/dev/null 2>&1; then nvidia-smi --query-gpu=name,memory.total --format=csv,noheader || true; else echo 'NVIDIA GPU: not detected'; fi
if command -v lscpu >/dev/null 2>&1; then echo "CPU: $(lscpu | awk -F: '/Model name/ {gsub(/^ +/,"",$2); print $2; exit}')"; fi
if command -v free >/dev/null 2>&1; then echo "RAM: $(free -h | awk '/Mem:/ {print $2}')"; fi
if command -v df >/dev/null 2>&1; then echo "Disk free at repo: $(df -h "$ROOT" | awk 'NR==2 {print $4}')"; fi

printf '\nPresets:\n'
echo '  1) Media server        (media, books, youtube)'
echo '  2) Media automation   (media, downloads)'
echo '  3) Personal cloud     (books, immich, file-sharing, file-server, security)'
echo '  4) Administration     (management, monitoring, automation)'
echo '  5) Movie night        (media, vocechat, amphitheatre)'
echo '  6) D&D creative       (homebrewery, books)'
echo '  7) Anime & tracking   (media, seanime, yamtrack)'
echo '  8) Music scrobbling   (media, music)'
echo '  9) Full homelab       (all projects)'
echo ' 10) Custom selection'
read -r -p 'Choose a preset [1-10]: ' preset
case "$preset" in
  1) selected=(media books youtube);;
  2) selected=(media downloads);;
  3) selected=(books immich file-sharing file-server security);;
  4) selected=(management monitoring automation);;
  5) selected=(media vocechat amphitheatre);;
  6) selected=(homebrewery books);;
  7) selected=(media seanime yamtrack);;
  8) selected=(media music);;
  9) selected=("${PROJECTS[@]}");;
  10)
    for i in "${!PROJECTS[@]}"; do printf '  %2d) %-14s %s\n' "$((i+1))" "${PROJECTS[$i]}" "${DESCRIPTIONS[$i]}"; done
    read -r -p 'Enter project numbers separated by spaces (e.g. 1 4 10): ' picks
    read -r -a pick_array <<< "$picks"
    selected=()
    for n in "${pick_array[@]}"; do
      if [[ ! "$n" =~ ^[0-9]+$ ]] || (( n < 1 || n > ${#PROJECTS[@]} )); then echo "Invalid selection: $n" >&2; exit 2; fi
      selected+=("${PROJECTS[$((n-1))]}")
    done
    ;;
  *) echo 'Invalid preset.' >&2; exit 2;;
esac

# Deduplicate selection while preserving order.
declare -A seen=(); unique=()
for p in "${selected[@]}"; do [[ -n "${seen[$p]:-}" ]] || { unique+=("$p"); seen[$p]=1; }; done
selected=("${unique[@]}")

printf '\nSelected projects:\n'
for p in "${selected[@]}"; do
  for i in "${!PROJECTS[@]}"; do [[ "${PROJECTS[$i]}" == "$p" ]] && printf '  - %-14s %s\n' "$p" "${DESCRIPTIONS[$i]}"; done
done

if [[ " ${selected[*]} " == *' youtube '* ]]; then
  val="$(sysctl -n vm.max_map_count 2>/dev/null || echo 0)"
  if [[ ! "$val" =~ ^[0-9]+$ ]] || (( val<262144 )); then echo "WARNING: set vm.max_map_count=262144 before Elasticsearch."; fi
fi
if [[ " ${selected[*]} " == *' downloads '* ]]; then
  echo 'VPN CHECK: Gluetun is the network namespace for qBittorrent. Enter valid provider credentials in compose/downloads/.env before starting downloads.'
fi
if [[ " ${selected[*]} " == *' security '* ]]; then echo 'SECURITY: Vaultwarden is private-only by default. Set up HTTPS/private access before using Bitwarden clients.'; fi
if [[ " ${selected[*]} " == *' management '* ]]; then echo 'SECURITY: Dockge mounts the Docker socket; treat it as host root access.'; fi
if [[ " ${selected[*]} " == *' tdarr '* ]]; then echo 'SAFETY: Tdarr source media is read-only and output goes to data/tdarr-staging. Test before promoting files.'; fi
if [[ " ${selected[*]} " == *' vocechat '* ]]; then echo 'VoceChat free community edition is limited to 20 members. Its web port is loopback-only until you enter a LAN IP below.'; fi
if [[ " ${selected[*]} " == *' amphitheatre '* ]]; then echo 'Amphitheatre local mode needs TCP 3005, 7880, 7881 and UDP 7882 reachable from clients. Browsers only allow microphone, camera and screen sharing on HTTPS or localhost; see docs/MOVIE-NIGHT.md.'; fi
if [[ " ${selected[*]} " == *' seanime '* ]]; then echo 'Seanime uses an unofficial community image and mounts your anime library read-only. Its built-in torrent streaming does not use the VPN; see docs/MUSIC-TRACKING-ANIME.md.'; fi
if [[ " ${selected[*]} " == *' silo '* ]]; then echo 'Silo generates SILO_SECRET_KEY, which encrypts credentials in its database: keep a copy of compose/silo/.env. See docs/SILO.md.'; fi
if [[ " ${selected[*]} " == *' dozzle '* || " ${selected[*]} " == *' beszel '* ]]; then echo 'Dozzle and Beszel read Docker through restricted socket proxies on private networks and stay off the shared network; see docs/LOGS-AND-HOST-STATS.md.'; fi
if [[ " ${selected[*]} " == *' music '* ]]; then echo 'Music: bootstrap seeds the Maloja API key. Add your sources (for example JELLYFIN_URL, JELLYFIN_APIKEY, JELLYFIN_USER) to compose/music/.env; see docs/MUSIC-TRACKING-ANIME.md.'; fi
if [[ " ${selected[*]} " == *' yamtrack '* ]]; then echo 'Yamtrack sign-ups stay open until you create your account; then set YAMTRACK_REGISTRATION=false in compose/yamtrack/.env.'; fi
if [[ " ${selected[*]} " == *' homebrewery '* && ! -f "$ROOT/sources/homebrewery/Dockerfile" ]]; then
  read -r -p 'Fetch the pinned Homebrewery source now? [Y/n] ' answer
  if [[ "$answer" =~ ^[Nn]$ ]]; then
    echo 'Homebrewery was selected but its source is required; rerun the wizard after fetching it.' >&2
    exit 2
  fi
  "$ROOT/scripts/install-homebrewery.sh"
fi

read -r -p $'\nRun bootstrap to generate directories, .env files, secrets and networks? [Y/n] ' answer
if [[ ! "$answer" =~ ^[Nn]$ ]]; then "$ROOT/scripts/bootstrap.sh"; fi

# set_env FILE KEY VALUE: set KEY in an env file, appending it when absent.
set_env() {
  python3 - "$1" "$2" "$3" <<'PYTHON'
from pathlib import Path
import sys
path, key, value = Path(sys.argv[1]), sys.argv[2], sys.argv[3]
lines = path.read_text().splitlines() if path.exists() else []
out, found = [], False
for line in lines:
    if line.startswith(key + '='):
        out.append(f'{key}={value}'); found = True
    else:
        out.append(line)
if not found:
    out.append(f'{key}={value}')
path.write_text('\n'.join(out) + '\n'); path.chmod(0o600)
PYTHON
}

if [[ " ${selected[*]} " == *' vocechat '* || " ${selected[*]} " == *' amphitheatre '* ]]; then
  read -r -p 'Server LAN IP that friends use for chat and movie-night services (blank = this machine only): ' lan_ip
  if [[ -n "$lan_ip" ]]; then
    if [[ ! "$lan_ip" =~ ^[0-9]{1,3}(\.[0-9]{1,3}){3}$ ]]; then echo "Not an IPv4 address: $lan_ip" >&2; exit 2; fi
    for entry in vocechat:VOCECHAT_BIND_IP amphitheatre:AMPHITHEATRE_BIND_IP; do
      project="${entry%%:*}"; key="${entry#*:}"
      if [[ " ${selected[*]} " == *" $project "* && -f "$ROOT/compose/$project/.env" ]]; then set_env "$ROOT/compose/$project/.env" "$key" "$lan_ip"; fi
    done
    echo "Selected chat/movie-night services will listen on $lan_ip."
  fi
fi

if [[ -f "$ROOT/compose/management/.env" ]]; then
  read -r -p 'Hostname/IP for Homepage links and Host header (e.g. 100.x.y.z:3001 or dashboard.example.com; blank keeps defaults): ' dashboard_host
  if [[ -n "$dashboard_host" ]]; then
    python3 - "$ROOT/appdata/homepage/config/services.yaml" "$ROOT/compose/management/.env" "$dashboard_host" <<'PYTHON'
from pathlib import Path
import sys
services=Path(sys.argv[1]); env=Path(sys.argv[2]); host=sys.argv[3]
text=services.read_text()
if 'SERVER-IP' in text:
    services.write_text(text.replace('SERVER-IP', host.split(':',1)[0]))
else:
    print('Note: services.yaml no longer contains SERVER-IP (already customised); edit its links by hand.')
lines=env.read_text().splitlines(); key='HOMEPAGE_ALLOWED_HOSTS'
out=[]; found=False
for line in lines:
    if line.startswith(key+'='):
        out.append(f'{key}={host}'); found=True
    else: out.append(line)
if not found: out.append(f'{key}={host}')
env.write_text('\n'.join(out)+'\n'); env.chmod(0o600)
PYTHON
  fi
fi

if [[ " ${selected[*]} " == *' immich '* && ! -f "$ROOT/compose/immich/compose.yaml" ]]; then
  read -r -p 'Download official Immich Compose files now? [Y/n] ' answer
  [[ "$answer" =~ ^[Nn]$ ]] || "$ROOT/scripts/install-immich.sh"
fi

printf '\nValidation and deployment plan:\n'
for p in "${selected[@]}"; do
  if [[ "$p" == immich ]]; then [[ -f "$ROOT/compose/immich/compose.yaml" ]] || { echo 'Immich not installed; skipping.'; continue; }; fi
  if [[ -f "$ROOT/compose/$p/compose.yaml" ]]; then
    env="$ROOT/compose/$p/.env"; [[ -f "$env" ]] || env="$ROOT/compose/$p/.env.example"
    docker compose --project-name "$p" --env-file "$env" -f "$ROOT/compose/$p/compose.yaml" config --quiet
  fi
done
printf '\nSelected projects validated.\n'
read -r -p 'Lock current image digests before deployment? [Y/n] ' answer
if [[ ! "$answer" =~ ^[Nn]$ ]]; then
  for p in "${selected[@]}"; do [[ "$p" == immich ]] && continue; "$ROOT/scripts/lock-images.sh" "$p"; done
fi
read -r -p 'Start selected projects now? [y/N] ' answer
if [[ "$answer" =~ ^[Yy]$ ]]; then
  failed=()
  for p in "${selected[@]}"; do "$ROOT/scripts/stack" up "$p" || failed+=("$p"); done
  if (( ${#failed[@]} )); then
    printf '\nCould not start: %s\nFix the messages above (for example VPN credentials) and run ./homelab up <project>.\n' "${failed[*]}" >&2
    exit 1
  fi
  if [[ " ${selected[*]} " == *' beszel '* ]]; then
    "$ROOT/scripts/beszel-register.sh" || echo 'Run ./homelab beszel-register once the Beszel hub is up to add its bundled agent.' >&2
  fi
else
  echo "No containers started. Run: ./homelab up <project>"
fi
