# Silo: media server for video, audio and books

> One server for films, series, audiobooks, ebooks, podcasts and manga, usable from Jellyfin- and Audiobookshelf-compatible apps.

| | |
|---|---|
| **Project** | `silo` |
| **Start it** | `./homelab up silo` |
| **Settings** | `compose/silo/.env`, created by `./homelab bootstrap` |
| **Apps** | Silo |

Addresses below use `127.0.0.1`, which means this machine only. To reach an app from other devices, set `HOST_BIND_IP` in `compose/silo/.env` to the server's LAN IP and start the project again.

Every app below also has its own page, in a folder next to this file (those folders hold documentation only).

## Silo
*Media server* · container `silo` · [own page](silo/info.md)

<!-- app -->
Silo is a self-hosted media server for films, series, audiobooks, ebooks, podcasts and manga. It also answers Jellyfin/Emby and Audiobookshelf requests, so existing apps for those can connect to it. **Silo is pre-release:** upstream warns that APIs, configuration and database migrations may change before the first stable release, and asks you to back up before updating.

- **In this kit:** It uses Silo's official all-in-one image, which runs its own PostgreSQL and Redis inside the container, so nothing else needs deploying. Your media (`/mnt/media`) and books (`/mnt/books`) are mounted read-only. `./homelab bootstrap` generates `SILO_SECRET_KEY`, which encrypts credentials stored in Silo's database: keep a copy of `compose/silo/.env`.
- **Open it:**
  - Web interface: <http://127.0.0.1:8092>
  - Jellyfin/Emby-compatible API (for Infuse, Findroid and similar apps): <http://127.0.0.1:8097>
  - Audiobookshelf-compatible API: <http://127.0.0.1:13378>
- **Your data:** `appdata/silo/config/` holds Silo's state and its database (backed up while the container is stopped; Silo asks for two minutes to shut down). `appdata/silo/transcode/` and `appdata/silo/download-artifacts/` are scratch space and are not backed up.
- **Learn more:** [github.com/Silo-Server/silo-server](https://github.com/Silo-Server/silo-server)
<!-- /app -->

## Good to know

- Add libraries in Silo's admin area under `/mnt/media/...` and `/mnt/books/...`.
- An NVIDIA GPU is used for transcoding automatically when available (`HOMELAB_GPU`, `docs/NVIDIA.md`).

## More

- [README](../../README.md): how to install and run the whole kit.
- [docs/SILO.md](../../docs/SILO.md)
- [docs/NVIDIA.md](../../docs/NVIDIA.md)
- [docs/BACKUPS.md](../../docs/BACKUPS.md)
