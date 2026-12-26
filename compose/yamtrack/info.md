# Yamtrack: track what you watch, read and play

> A personal tracker for movies, shows, anime, manga, games, books, comics and board games.

| | |
|---|---|
| **Project** | `yamtrack` |
| **Start it** | `./homelab up yamtrack` |
| **Settings** | `compose/yamtrack/.env`, created by `./homelab bootstrap` |
| **Apps** | Yamtrack |

Addresses below use `127.0.0.1`, which means this machine only. To reach an app from other devices, set `HOST_BIND_IP` in `compose/yamtrack/.env` to the server's LAN IP and start the project again.

Every app below also has its own page, in a folder next to this file (those folders hold documentation only).

## Yamtrack
*Media tracker* · container `yamtrack` · [own page](yamtrack/info.md)

<!-- app -->
Yamtrack is a self-hosted media tracker. Keep lists of what you have watched, read or played, with ratings, progress and statistics, and import your history from services such as MyAnimeList, AniList and Trakt.

- **In this kit:** Sign-ups are open until you create your own account; then set `YAMTRACK_REGISTRATION=false`. Jellyfin can send webhooks to it over the shared `media` network (`http://yamtrack:8000/webhook/jellyfin/<token>`).
- **Open it:** <http://127.0.0.1:8002>
- **Your data:** `appdata/yamtrack/db/` holds the SQLite database.
- **Learn more:** [github.com/FuzzyGrim/Yamtrack](https://github.com/FuzzyGrim/Yamtrack)
<!-- /app -->

## Supporting services

- **Redis** (container `yamtrack-redis`, [own page](redis/info.md)): An in-memory store that holds Yamtrack's background task queue. Internal only; nothing to configure. [redis.io](https://redis.io)

## Good to know

- Provider keys (`TMDB_API`, `MAL_API`, ...) are optional; add them to `compose/yamtrack/.env` only if you want your own.

## More

- [README](../../README.md): how to install and run the whole kit.
- [docs/MUSIC-TRACKING-ANIME.md](../../docs/MUSIC-TRACKING-ANIME.md)
