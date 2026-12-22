# Default host ports

All web interfaces bind to `127.0.0.1` by default. Change bind addresses deliberately for LAN or proxy access. Ports may be overridden in project `.env` files. The defaults are chosen so that no two projects collide; `tests/test_consistency.py` enforces this.

| Service | Host port | Notes |
|---|---:|---|
| Jellyfin | 8096/tcp, 7359/udp | Set `JELLYFIN_BIND_IP` for LAN clients |
| Shoko | 8111 | localhost |
| Seerr | 5055 | localhost |
| Sonarr | 8989 | localhost |
| Radarr | 7878 | localhost |
| Prowlarr | 9696 | localhost |
| Bazarr | 6767 | localhost |
| qBittorrent Web UI | 8080 | Published by Gluetun |
| Tube Archivist | 8000 | localhost |
| Seanime | 43211 | localhost; unofficial community image |
| Silo | 8092 | localhost; web UI of the all-in-one media server |
| Silo (Jellyfin/Emby-compatible API) | 8097 | localhost; for Infuse, Findroid and similar apps |
| Silo (Audiobookshelf-compatible API) | 13378 | localhost |
| Dozzle | 8084 | localhost; its socket proxy has no published port |
| Beszel | 8090 | localhost; the agent and socket proxy have no published ports |
| Yamtrack | 8002 | localhost; its Redis is internal |
| Maloja | 42010 | localhost |
| Multi-Scrobbler | 9078 | localhost |
| Kavita | 5000 | localhost |
| Pingvin Share X | 3000 | localhost |
| Copyparty | 3923 | localhost |
| Tdarr web / server | 8265 / 8266 | localhost |
| Vaultwarden | 8085 | localhost; HTTPS/private access required |
| Dockge | 5001 | localhost; Docker socket admin access |
| Homepage | 3001 | localhost |
| Uptime Kuma | 3002 | localhost |
| Grafana | 3003 | localhost |
| Prometheus | 9090 | localhost |
| n8n | 5678 | localhost |
| ntfy | 8088 | localhost |
| VoceChat | 3004 | localhost; free community edition up to 20 members |
| Amphitheatre app | 3005 | localhost; set `AMPHITHEATRE_BIND_IP` for LAN clients |
| Amphitheatre operator console | 3006 | loopback only; do not expose |
| Amphitheatre LiveKit | 7880/tcp, 7881/tcp, 7882/udp | bind to LAN IP only when LAN voice/video is needed |
| Homebrewery | 8001 | localhost; MongoDB is internal and has no published port |
| Elasticsearch / Redis | not published | Internal network only |
