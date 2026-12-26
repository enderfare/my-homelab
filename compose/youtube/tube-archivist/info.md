# Tube Archivist

> YouTube archive. Part of the **YouTube: Tube Archivist** project.

| | |
|---|---|
| **App** | Tube Archivist |
| **Container** | `tubearchivist` |
| **Project** | [`youtube`](../info.md): Tube Archivist |
| **Start it** | `./homelab up youtube` (starts the whole project) |
| **Settings** | `compose/youtube/.env`, created by `./homelab bootstrap` |

Addresses below use `127.0.0.1`, which means this machine only. To reach an app from other devices, set `HOST_BIND_IP` in `compose/youtube/.env` to the server's LAN IP and start the project again.

<!-- app -->
Tube Archivist is a self-hosted YouTube media server. Subscribe to channels and playlists, download the videos, and browse, search and play them from your own archive, even if they disappear from YouTube.

- **In this kit:** Videos are stored in `data/youtube/`. It needs two helper services in this project, Elasticsearch and Redis. Only download what you are allowed to keep.
- **Open it:** <http://127.0.0.1:8000>
- **Your data:** `data/youtube/` holds the videos; `appdata/tubearchivist/` holds its cache, Redis and Elasticsearch data.
- **Learn more:** [tubearchivist.com](https://www.tubearchivist.com)
<!-- /app -->

## Other apps in this project

- [Elasticsearch](../elasticsearch/info.md): supporting service
- [Redis](../redis/info.md): supporting service

## Good to know

- The first start can take a minute while Elasticsearch initialises.

## More

- [Project overview](../info.md): every app in this project.
- [README](../../../README.md): how to install and run the whole kit.
- [docs/BACKUPS.md](../../../docs/BACKUPS.md)
