# Service catalog

## Included in this repository

Jellyfin, Shoko, Seerr, Sonarr, Radarr, Prowlarr, Bazarr, Gluetun, qBittorrent, Tube Archivist, Redis, Elasticsearch, Kavita, Immich (official upstream bundle), Pingvin Share X, Copyparty, Tdarr, Vaultwarden, Dockge, Homepage, Uptime Kuma, Prometheus, Grafana, Node Exporter, cAdvisor, NVIDIA DCGM Exporter, n8n, ntfy, VoceChat, Amphitheatre (with LiveKit and Valkey), Homebrewery (with MongoDB), Seanime, Silo, Maloja, Multi-Scrobbler, Yamtrack (with Redis), Dozzle and Beszel (each with a restricted Docker socket proxy).

## Music, tracking and anime

| Application | Role | Notes |
|---|---|---|
| Seanime | Anime media server and AniList manager | The project publishes no Docker image; this kit uses a community image that builds the upstream source. The anime library is mounted read-only by default. |
| Maloja | Self-hosted music scrobble database | Pinned to the `py` tag as its maintainer recommends; SQLite data under `appdata/maloja`. |
| Multi-Scrobbler | Collects plays from Jellyfin, Spotify and others and scrobbles them to Maloja (and optionally Last.fm or ListenBrainz) | Official image; configured through `compose/music/.env` or JSON files under `appdata/multi-scrobbler`. |
| Yamtrack | Tracks anime, manga, movies, TV, games, books and more | Official image with Redis; SQLite data under `appdata/yamtrack/db`. |

Uptime Kuma, the availability monitor, is already part of the `monitoring` project; see `docs/MUSIC-TRACKING-ANIME.md` for the monitor addresses of these services.

## Media server and operations tools

| Application | Role | Notes |
|---|---|---|
| Silo | Media server for films, series, audiobooks, ebooks, podcasts and manga | Pre-release upstream. Official all-in-one image with its own PostgreSQL and Redis; Jellyfin- and Audiobookshelf-compatible APIs; libraries mounted read-only. |
| Dozzle | Live Docker log viewer | Reads logs through a socket proxy that allows only GET requests; off the shared network. |
| Beszel | Host and container statistics with alerts | Hub plus agent; the agent reads Docker through its own socket proxy; off the shared network. |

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
