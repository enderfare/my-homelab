# Music scrobbling, media tracking and anime

Three independent projects, none required by the others: `music` (Maloja and Multi-Scrobbler), `yamtrack` and `seanime`. All web interfaces bind to `127.0.0.1` by default; set `HOST_BIND_IP` in a project's `.env` to the server's LAN IP to reach one from other devices.

## Music scrobbling: `music`

**Maloja** is your own scrobble database and statistics site. It is in maintenance mode: its author ships security updates only and is working on a successor (`maloja-rs`), but it works as it is. **Multi-Scrobbler** watches the places you listen (Jellyfin, Spotify and many others) and scrobbles every play to Maloja, and optionally to Last.fm or ListenBrainz as well.

1. Run `./homelab bootstrap` before the first start. It generates the Maloja admin password and an API key (both in `compose/music/.env`) and writes the key to `appdata/maloja/apikeys.yml`, so Multi-Scrobbler can scrobble to Maloja as soon as both start. If Maloja was already running, restart it with `./homelab restart music` so it reads the key.
2. Run `./homelab up music`. Maloja is at `http://127.0.0.1:42010` (log in to its admin area with `MALOJA_FORCE_PASSWORD`; the password is re-applied on every start, so change it in `.env`). Multi-Scrobbler is at `http://127.0.0.1:9078`.
3. Add a source. For Jellyfin, create an API key in Jellyfin (Dashboard, API Keys) and uncomment `JELLYFIN_URL=http://jellyfin:8096`, `JELLYFIN_APIKEY` and `JELLYFIN_USER` (the account whose plays are scrobbled) in `compose/music/.env`, then run `./homelab up music`. Multi-Scrobbler reaches Jellyfin by name over the shared `media` network, so the `media` project must be running.
4. For Spotify, register `http://127.0.0.1:9078/callback` as a redirect URI in your Spotify app (Spotify rejects `localhost`) and set `SPOTIFY_CLIENT_ID`, `SPOTIFY_CLIENT_SECRET` and `SPOTIFY_REDIRECT_URI`. When you open the Multi-Scrobbler dashboard from another device, also set `BASE_URL`. Other sources and clients (Plex, Subsonic, MPD, Last.fm, ListenBrainz) are described in the [Multi-Scrobbler documentation](https://docs.multi-scrobbler.app/); they can be added as JSON files under `appdata/multi-scrobbler/`.

Other scrobblers can write to Maloja directly. Maloja speaks its own API as well as the ListenBrainz and Last.fm protocols, and its maintainer recommends a separate API key per scrobbler (Maloja's settings page or `apikeys.yml`).

The image is pinned to the `py` tag because Maloja's maintainer warns against `latest`. Its data (SQLite) is under `appdata/maloja` and is included in the Restic backup while the containers are stopped.

## Media tracking: `yamtrack`

[Yamtrack](https://github.com/FuzzyGrim/Yamtrack) tracks anime, manga, movies, TV, games, books and more, and imports from services such as MyAnimeList, AniList and Trakt.

1. Run `./homelab up yamtrack` and open `http://127.0.0.1:8002`.
2. Register your account. Sign-ups are open until you do; afterwards set `YAMTRACK_REGISTRATION=false` in `compose/yamtrack/.env` and run `./homelab up yamtrack`.
3. Optional: add provider keys (`TMDB_API`, `MAL_API`, ...) to `.env`. Only variables you set are passed on, because Yamtrack has built-in defaults for some of them.
4. Jellyfin integration: Yamtrack is on the `media` network, so Jellyfin's webhook plugin can post to `http://yamtrack:8000/webhook/jellyfin/<token>`; the token is shown in Yamtrack's integration settings.
5. Behind a reverse proxy set `YAMTRACK_URLS` to the public address (for example `https://yamtrack.example.org`).

Data is a SQLite database in `appdata/yamtrack/db`; Redis only holds a task queue.

## Anime: `seanime`

[Seanime](https://github.com/5rahim/seanime) is an anime media server and manager with AniList integration. The project does not publish a Docker image; this kit uses the community image `ethxn/seanime`, which builds the upstream source, bundles a checksum-verified Jellyfin FFmpeg and drops privileges to `PUID`/`PGID`. Review it, pin it with `./homelab lock seanime`, or set `IMAGE_SEANIME` to an image you prefer.

1. Run `./homelab up seanime` and open `http://127.0.0.1:43211`.
2. Complete Seanime's setup and sign in with AniList. Set the anime library to `/data/media/anime`.
3. qBittorrent: in Seanime's settings choose qBittorrent, host `gluetun`, port `8080`, with your qBittorrent credentials. Seanime joins the `downloads` network for this, and qBittorrent listens inside Gluetun's network namespace. Torrents land in `/data/downloads`, the same path in both containers, so no path mapping is needed.
4. The library and downloads are mounted read-only. That is enough to scan, play and manage downloads through qBittorrent; set `SEANIME_LIBRARY_MODE=rw` only if you want to delete or move files from Seanime's UI.

Things to know:

- Seanime's built-in torrent streaming and debrid features do not use the VPN. Torrents added through qBittorrent (the `downloads` project) do.
- Without a server password Seanime only accepts requests whose Host is `localhost`, a private LAN address or a Tailscale address. If you reach it through a DNS name, set a server password in its settings.
- Shoko and Jellyfin keep working on the same library; Seanime only reads it.
- Transcoding uses the CPU unless the NVIDIA overlay applies (`HOMELAB_GPU`, see `docs/NVIDIA.md`). Direct play needs no GPU.

## Monitoring with Uptime Kuma

Uptime Kuma is already part of the `monitoring` project (`http://127.0.0.1:3002`). The new web services are on the shared `observability` network, so create these monitors by container name:

| Service | Monitor type | Address |
|---|---|---|
| Maloja | HTTP(s), expect 200 | `http://maloja:42010/apis/mlj_1/serverinfo` |
| Multi-Scrobbler | HTTP(s), expect 200 | `http://multi-scrobbler:9078/api/version` |
| Yamtrack | HTTP(s), expect 200 | `http://yamtrack:8000/health/` |
| Seanime | TCP port | `seanime`, port `43211` |

A TCP monitor is the dependable choice for Seanime, because its HTTP API refuses Host names that are not local or private addresses. Add an ntfy notification (the `automation` project) to each monitor to be told when one stops answering.
