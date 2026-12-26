# Architecture

## Compose projects

Projects are independently deployed under `compose/<project>/compose.yaml`. Their data lives under `appdata/` and user libraries under `data/`. The repository uses named external bridge networks created by `scripts/bootstrap.sh`:

| Network | Intended members |
|---|---|
| `media` | Jellyfin, Shoko, Seerr, Sonarr, Radarr, Bazarr, Tdarr, Multi-Scrobbler, Yamtrack |
| `downloads` | Sonarr, Radarr, Prowlarr, Gluetun, Seanime; qBittorrent shares Gluetun network namespace |
| `youtube` | Tube Archivist, Redis, Elasticsearch |
| `books` | Kavita |
| `sharing` | Pingvin Share X |
| `files` | Copyparty |
| `security` | Vaultwarden |
| `automation` | n8n, ntfy |
| `observability` | Selected app containers, Prometheus, exporters, Grafana and Uptime Kuma |

VoceChat, Amphitheatre, Homebrewery and Dockge use their own default project networks and are not members of any shared network. Maloja and the Redis instance of Yamtrack are reachable only inside their own project network.

Services attach to `observability` when they need to be reachable by monitoring tools. This is a deliberately shared metrics/control plane; do not attach databases or administrative endpoints to unrelated networks without reason. Almost every project can reach this network, which is why Dockge (Docker socket) is kept off it and why Prometheus does not enable its reload/quit API. After editing `config/prometheus/prometheus.yml`, reload with `docker kill -s HUP prometheus`.

## Storage

- `appdata/`: application state, databases, caches and generated runtime configuration (SSD recommended). `config/` contains tracked, non-secret templates only.
- `data/media/`: anime, movies, TV and music.
- `data/downloads/`: incomplete and completed downloads. Keep download and library folders on the same filesystem if hardlinks are desired.
- `data/books/`: manga, comics and ebooks.
- `data/photos/`: Immich uploads.
- `data/youtube/`: Tube Archivist archive.
- `data/tdarr-staging/`: transcoded output for inspection before promotion.
- `appdata/vocechat/`, `appdata/amphitheatre/`: persistent chat and room data.
- `appdata/homebrewery/mongo/`: Homebrewery MongoDB data; include in backups.
- `backups/`: staging and Elasticsearch snapshot repository; actual Restic repository should be on a separate disk or remote target.

## Key integration paths

- Jellyfin and Shoko see the same media root as `/media`.
- Sonarr/Radarr/qBittorrent use `/data` so download and library paths are consistent.
- Tdarr source `/media` is read-only; output is `/staging`.
- Kavita sees `/manga`, `/comics` and `/books` read-only.
- qBittorrent runs with `network_mode: service:gluetun`; configure its download client in Sonarr/Radarr using host `gluetun` and port `8080`.

## Resource notes

Elasticsearch is memory hungry; configure its heap relative to total RAM and set `vm.max_map_count=262144`. Immich includes its own database/cache/ML services. NVIDIA GPU should be assigned only to selected media/ML workers; simultaneous Jellyfin, Tdarr and Immich workloads can compete for VRAM.

## Docker API access

Only a few services touch the Docker socket. Dockge needs full control and is the single exception, so it stays private and off the shared network. Dozzle and Beszel only need to read, and a `:ro` mount of the socket does not limit the API, so each gets its own `tecnativa/docker-socket-proxy` instead: the proxy is the only container that holds the socket, it allows GET requests for containers (plus info and images for Beszel) and nothing else, and it sits on an `internal` network (no internet, no published ports) that only its own tool shares. Neither tool is on `observability`, so no other project can reach them. A test (`tests/test_ops_and_silo.py`) fails if any other service starts mounting the socket.
