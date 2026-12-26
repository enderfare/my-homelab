# Music: Maloja and Multi-Scrobbler

> Keep your own, permanent history of the music you listen to.

| | |
|---|---|
| **Project** | `music` |
| **Start it** | `./homelab up music` |
| **Settings** | `compose/music/.env`, created by `./homelab bootstrap` |
| **Apps** | Maloja, Multi-Scrobbler |

Addresses below use `127.0.0.1`, which means this machine only. To reach an app from other devices, set `HOST_BIND_IP` in `compose/music/.env` to the server's LAN IP and start the project again.

Every app below also has its own page, in a folder next to this file (those folders hold documentation only).

## Maloja
*Scrobble database* · container `maloja` · [own page](maloja/info.md)

<!-- app -->
Maloja is a simple self-hosted database of the music you have listened to (each play is called a "scrobble"), with charts and statistics, like Last.fm but on your own server. Maloja is in maintenance mode: its author ships security updates only and is working on a successor, but it works as it is.

- **In this kit:** The image is pinned to the `py` tag, as its maintainer recommends. `./homelab bootstrap` generates the admin password and an API key, and seeds that key into Maloja so Multi-Scrobbler can scrobble on first start.
- **Open it:** <http://127.0.0.1:42010>
- **Your data:** `appdata/maloja/` holds the scrobble database (SQLite), settings and API keys.
- **Learn more:** [github.com/krateng/maloja](https://github.com/krateng/maloja)
<!-- /app -->

## Multi-Scrobbler
*Scrobbler* · container `multi-scrobbler` · [own page](multi-scrobbler/info.md)

<!-- app -->
Multi-Scrobbler watches your listening on many services (Jellyfin, Spotify and more) and scrobbles every play to the places you choose: here Maloja, optionally also Last.fm or ListenBrainz.

- **In this kit:** Maloja is already set up as its destination. Add a source such as Jellyfin by uncommenting a few lines in `compose/music/.env`. It reaches Jellyfin by name over the shared `media` network.
- **Open it:** <http://127.0.0.1:9078>
- **Your data:** `appdata/multi-scrobbler/` holds its configuration and state.
- **Learn more:** [docs.multi-scrobbler.app](https://docs.multi-scrobbler.app/)
<!-- /app -->

## Good to know

- Run `./homelab bootstrap` before the first start so the API key reaches both apps.

## More

- [README](../../README.md): how to install and run the whole kit.
- [docs/MUSIC-TRACKING-ANIME.md](../../docs/MUSIC-TRACKING-ANIME.md)
