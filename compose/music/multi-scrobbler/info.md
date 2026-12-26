# Multi-Scrobbler

> Scrobbler. Part of the **Music: Maloja and Multi-Scrobbler** project.

| | |
|---|---|
| **App** | Multi-Scrobbler |
| **Container** | `multi-scrobbler` |
| **Project** | [`music`](../info.md): Maloja, Multi-Scrobbler |
| **Start it** | `./homelab up music` (starts the whole project) |
| **Settings** | `compose/music/.env`, created by `./homelab bootstrap` |

Addresses below use `127.0.0.1`, which means this machine only. To reach an app from other devices, set `HOST_BIND_IP` in `compose/music/.env` to the server's LAN IP and start the project again.

<!-- app -->
Multi-Scrobbler watches your listening on many services (Jellyfin, Spotify and more) and scrobbles every play to the places you choose: here Maloja, optionally also Last.fm or ListenBrainz.

- **In this kit:** Maloja is already set up as its destination. Add a source such as Jellyfin by uncommenting a few lines in `compose/music/.env`. It reaches Jellyfin by name over the shared `media` network.
- **Open it:** <http://127.0.0.1:9078>
- **Your data:** `appdata/multi-scrobbler/` holds its configuration and state.
- **Learn more:** [docs.multi-scrobbler.app](https://docs.multi-scrobbler.app/)
<!-- /app -->

## Other apps in this project

- [Maloja](../maloja/info.md): Scrobble database

## Good to know

- Run `./homelab bootstrap` before the first start so the API key reaches both apps.

## More

- [Project overview](../info.md): every app in this project.
- [README](../../../README.md): how to install and run the whole kit.
- [docs/MUSIC-TRACKING-ANIME.md](../../../docs/MUSIC-TRACKING-ANIME.md)
