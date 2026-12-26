# Seanime: anime server and manager

> Manage and stream your anime library and read manga, built around your AniList account.

| | |
|---|---|
| **Project** | `seanime` |
| **Start it** | `./homelab up seanime` |
| **Settings** | `compose/seanime/.env`, created by `./homelab bootstrap` |
| **Apps** | Seanime |

Addresses below use `127.0.0.1`, which means this machine only. To reach an app from other devices, set `HOST_BIND_IP` in `compose/seanime/.env` to the server's LAN IP and start the project again.

Every app below also has its own page, in a folder next to this file (those folders hold documentation only).

## Seanime
*Anime media server* · container `seanime` · [own page](seanime/info.md)

<!-- app -->
Seanime is a media server with a web interface for managing your local anime library, streaming anime and reading manga. It works with your AniList account. It does not provide or host any media: you are responsible for obtaining media legally.

- **In this kit:** The Seanime project publishes no Docker image, so this kit uses the community image `ethxn/seanime` (source reviewed; pin it with `./homelab lock seanime`). Your anime library and downloads are mounted read-only (`SEANIME_LIBRARY_MODE`), and it reaches qBittorrent at `gluetun:8080`. Its built-in torrent streaming does not use the VPN; torrents added through qBittorrent do.
- **Open it:** <http://127.0.0.1:43211>
- **Your data:** `appdata/seanime/` holds the settings and database.
- **Learn more:** [github.com/5rahim/seanime](https://github.com/5rahim/seanime)
<!-- /app -->

## Good to know

- Set the anime library to `/data/media/anime` in Seanime's settings.
- Without a password Seanime only accepts requests addressed to localhost, a private LAN address or a Tailscale address. Set a server password in its settings before reaching it through a domain name.

## More

- [README](../../README.md): how to install and run the whole kit.
- [docs/MUSIC-TRACKING-ANIME.md](../../docs/MUSIC-TRACKING-ANIME.md)
- [docs/NVIDIA.md](../../docs/NVIDIA.md)
