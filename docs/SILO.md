# Silo

> **Silo is pre-release.** Upstream warns that its APIs, configuration and database migrations may change before the first stable release, and asks you to back up before updating. Run `./homelab backup` before every Silo update and expect to read its release notes.

[Silo](https://github.com/Silo-Server/silo-server) is a media server for films, series, audiobooks, ebooks, podcasts and manga. It also answers Jellyfin/Emby and Audiobookshelf API requests, so apps such as Infuse and Findroid can connect to it. It runs next to Jellyfin without conflict (different ports); use one, the other, or both.

The `silo` project uses Silo's official all-in-one image. PostgreSQL (with pgvector) and Redis run inside the same container, so there is nothing else to deploy or configure.

## Setup

1. Run `./homelab bootstrap`. It generates `SILO_SECRET_KEY` in `compose/silo/.env`. The key encrypts credentials stored in Silo's database: **keep a separate copy**, because without it those credentials cannot be recovered.
2. Run `./homelab up silo` and open `http://127.0.0.1:8092`. The first visit creates the administrator account.
3. Add libraries in the admin area. Your media is mounted read-only at `/mnt/media` (`movies`, `tv`, `anime`, `music`) and your books at `/mnt/books` (`manga`, `comics`, `ebooks`).
4. Point Jellyfin-compatible apps at `http://SERVER-IP:8097` and Audiobookshelf-compatible apps at `http://SERVER-IP:13378`. All three ports bind to `127.0.0.1` until you set `HOST_BIND_IP` in `compose/silo/.env`.

## Good to know

- **Backups.** Silo's state and its PostgreSQL and Redis data live in `appdata/silo/config`, which the Restic backup includes while the container is stopped. Silo asks Docker for two minutes to shut its database down and `./homelab backup` waits that long. `appdata/silo/transcode` and `appdata/silo/download-artifacts` are scratch space and are not backed up.
- **GPU.** With an NVIDIA GPU and the Docker NVIDIA runtime, `./homelab` adds `compose/silo/compose.nvidia.yaml` automatically (`HOMELAB_GPU`, see `docs/NVIDIA.md`). For VA-API (Intel/AMD) add the `/dev/dri` device and render group lines from the commented block in Silo's own `docker-compose.yml`.
- **Search.** Set `SILO_ENABLE_MEILISEARCH=true` for bundled typo-tolerant search (it uses more memory).
- **Remote access.** Put it behind HTTPS and set `SILO_PUBLIC_URL` to the public address. The compose file leaves out the optional `NET_ADMIN` capability (TCP tuning) and the direct UDP port, which only matter for remote streaming.
- **Metadata.** Provider keys and most other settings are managed in Silo's admin area.
