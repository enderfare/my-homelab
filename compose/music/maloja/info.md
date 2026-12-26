# Maloja

> Scrobble database. Part of the **Music: Maloja and Multi-Scrobbler** project.

| | |
|---|---|
| **App** | Maloja |
| **Container** | `maloja` |
| **Project** | [`music`](../info.md): Maloja, Multi-Scrobbler |
| **Start it** | `./homelab up music` (starts the whole project) |
| **Settings** | `compose/music/.env`, created by `./homelab bootstrap` |

Addresses below use `127.0.0.1`, which means this machine only. To reach an app from other devices, set `HOST_BIND_IP` in `compose/music/.env` to the server's LAN IP and start the project again.

<!-- app -->
Maloja is a simple self-hosted database of the music you have listened to (each play is called a "scrobble"), with charts and statistics, like Last.fm but on your own server. Maloja is in maintenance mode: its author ships security updates only and is working on a successor, but it works as it is.

- **In this kit:** The image is pinned to the `py` tag, as its maintainer recommends. `./homelab bootstrap` generates the admin password and an API key, and seeds that key into Maloja so Multi-Scrobbler can scrobble on first start.
- **Open it:** <http://127.0.0.1:42010>
- **Your data:** `appdata/maloja/` holds the scrobble database (SQLite), settings and API keys.
- **Learn more:** [github.com/krateng/maloja](https://github.com/krateng/maloja)
<!-- /app -->

## Other apps in this project

- [Multi-Scrobbler](../multi-scrobbler/info.md): Scrobbler

## Good to know

- Run `./homelab bootstrap` before the first start so the API key reaches both apps.

## More

- [Project overview](../info.md): every app in this project.
- [README](../../../README.md): how to install and run the whole kit.
- [docs/MUSIC-TRACKING-ANIME.md](../../../docs/MUSIC-TRACKING-ANIME.md)
