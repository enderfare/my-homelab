# Redis

> Supporting service for Tube Archivist, in the `youtube` project.

| | |
|---|---|
| **Service** | Redis |
| **Container** | `archivist-redis` |
| **Project** | [`youtube`](../info.md): Tube Archivist |
| **Start it** | `./homelab up youtube` (starts the whole project) |
| **Settings** | `compose/youtube/.env`, created by `./homelab bootstrap` |

<!-- app -->
An in-memory store used as a cache and task queue. Internal only. [redis.io](https://redis.io)
<!-- /app -->

## Other apps in this project

- [Tube Archivist](../tube-archivist/info.md): YouTube archive
- [Elasticsearch](../elasticsearch/info.md): supporting service

## Good to know

- The first start can take a minute while Elasticsearch initialises.

## More

- [Project overview](../info.md): every app in this project.
- [README](../../../README.md): how to install and run the whole kit.
- [docs/BACKUPS.md](../../../docs/BACKUPS.md)
