# Redis

> Supporting service for Yamtrack, in the `yamtrack` project.

| | |
|---|---|
| **Service** | Redis |
| **Container** | `yamtrack-redis` |
| **Project** | [`yamtrack`](../info.md): Yamtrack |
| **Start it** | `./homelab up yamtrack` (starts the whole project) |
| **Settings** | `compose/yamtrack/.env`, created by `./homelab bootstrap` |

<!-- app -->
An in-memory store that holds Yamtrack's background task queue. Internal only; nothing to configure. [redis.io](https://redis.io)
<!-- /app -->

## Other apps in this project

- [Yamtrack](../yamtrack/info.md): Media tracker

## Good to know

- Provider keys (`TMDB_API`, `MAL_API`, ...) are optional; add them to `compose/yamtrack/.env` only if you want your own.

## More

- [Project overview](../info.md): every app in this project.
- [README](../../../README.md): how to install and run the whole kit.
- [docs/MUSIC-TRACKING-ANIME.md](../../../docs/MUSIC-TRACKING-ANIME.md)
