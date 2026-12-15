# Service catalog

## Included in this repository

Jellyfin, Shoko, Seerr, Sonarr, Radarr, Prowlarr, Bazarr, Gluetun, qBittorrent, Tube Archivist, Redis, Elasticsearch, Kavita, Immich (official upstream bundle), Pingvin Share X, Copyparty, Tdarr, Vaultwarden, Dockge, Homepage, Uptime Kuma, Prometheus, Grafana, Node Exporter, cAdvisor, NVIDIA DCGM Exporter, n8n, ntfy, VoceChat, Amphitheatre (with LiveKit and Valkey), and Homebrewery (with MongoDB).

## Communication and creative tools

| Application | Role | Notes |
|---|---|---|
| VoceChat | Persistent small-group text chat | Official Docker image; free community edition is limited to 20 members. |
| Amphitheatre | Temporary rooms for movie nights and hangouts | Text, voice, camera and screen sharing. This repository includes a LAN-first setup; internet-facing use requires HTTPS, DNS and the upstream reverse-proxy guide. |
| Homebrewery | D&D homebrew document editor | Builds the upstream application locally from a pinned Git commit; MongoDB stores its data. MongoDB 8 requires a CPU with AVX support. |

## Optional future additions

| Application | Purpose | Consideration |
|---|---|---|
| Audiobookshelf | Audiobooks and podcasts | Useful alongside Kavita |
| Navidrome | Music streaming | Use if you maintain a local music library |
| Paperless-ngx | Document OCR and archive | Include a database and backup plan |
| Nextcloud | Personal cloud collaboration | Heavier than simple file sync |
| Syncthing | Device-to-device sync | Not a replacement for backup |
| Home Assistant | Smart home | Consider hardware and network integrations |
| AdGuard Home | DNS filtering | Plan DNS failover before using as sole DNS |
| Authentik | SSO and identity | Configure carefully; not a substitute for app security |
| Ollama + Open WebUI | Local AI | Depends heavily on GPU VRAM |
| Frigate | NVR and object detection | Requires camera/network planning |
| Jellystat | Jellyfin statistics | Optional analytics |
| Stirling PDF | PDF tools | Protect document uploads |
| Mealie | Recipes and meal planning | Lightweight personal productivity |

Avoid deploying overlapping services without a clear need (for example Dockge and Portainer, or Kavita and Komga).
