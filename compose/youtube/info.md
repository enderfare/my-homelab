# YouTube: Tube Archivist

> Subscribe to YouTube channels, archive the videos you care about, and search and watch them from your own server.

| | |
|---|---|
| **Project** | `youtube` |
| **Start it** | `./homelab up youtube` |
| **Settings** | `compose/youtube/.env`, created by `./homelab bootstrap` |
| **Apps** | Tube Archivist |

Addresses below use `127.0.0.1`, which means this machine only. To reach an app from other devices, set `HOST_BIND_IP` in `compose/youtube/.env` to the server's LAN IP and start the project again.

Every app below also has its own page, in a folder next to this file (those folders hold documentation only).

## Tube Archivist
*YouTube archive* · container `tubearchivist` · [own page](tube-archivist/info.md)

<!-- app -->
Tube Archivist is a self-hosted YouTube media server. Subscribe to channels and playlists, download the videos, and browse, search and play them from your own archive, even if they disappear from YouTube.

- **In this kit:** Videos are stored in `data/youtube/`. It needs two helper services in this project, Elasticsearch and Redis. Only download what you are allowed to keep.
- **Open it:** <http://127.0.0.1:8000>
- **Your data:** `data/youtube/` holds the videos; `appdata/tubearchivist/` holds its cache, Redis and Elasticsearch data.
- **Learn more:** [tubearchivist.com](https://www.tubearchivist.com)
<!-- /app -->

## Supporting services

- **Elasticsearch** (container `archivist-es`, [own page](elasticsearch/info.md)): The search engine and index behind Tube Archivist. It needs the host setting `vm.max_map_count=262144` (`./homelab doctor` checks it). Backups take an Elasticsearch snapshot instead of copying its raw files. [elastic.co](https://www.elastic.co/elasticsearch)
- **Redis** (container `archivist-redis`, [own page](redis/info.md)): An in-memory store used as a cache and task queue. Internal only. [redis.io](https://redis.io)

## Good to know

- The first start can take a minute while Elasticsearch initialises.

## More

- [README](../../README.md): how to install and run the whole kit.
- [docs/BACKUPS.md](../../docs/BACKUPS.md)
