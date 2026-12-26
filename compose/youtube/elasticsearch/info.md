# Elasticsearch

> Supporting service for Tube Archivist, in the `youtube` project.

| | |
|---|---|
| **Service** | Elasticsearch |
| **Container** | `archivist-es` |
| **Project** | [`youtube`](../info.md): Tube Archivist |
| **Start it** | `./homelab up youtube` (starts the whole project) |
| **Settings** | `compose/youtube/.env`, created by `./homelab bootstrap` |

<!-- app -->
The search engine and index behind Tube Archivist. It needs the host setting `vm.max_map_count=262144` (`./homelab doctor` checks it). Backups take an Elasticsearch snapshot instead of copying its raw files. [elastic.co](https://www.elastic.co/elasticsearch)
<!-- /app -->

## Other apps in this project

- [Tube Archivist](../tube-archivist/info.md): YouTube archive
- [Redis](../redis/info.md): supporting service

## Good to know

- The first start can take a minute while Elasticsearch initialises.

## More

- [Project overview](../info.md): every app in this project.
- [README](../../../README.md): how to install and run the whole kit.
- [docs/BACKUPS.md](../../../docs/BACKUPS.md)
