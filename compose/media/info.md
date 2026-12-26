# Media: Jellyfin, Shoko and Seerr

> Stream your films, series, anime and music at home, keep your anime collection organised, and let people request more.

| | |
|---|---|
| **Project** | `media` |
| **Start it** | `./homelab up media` |
| **Settings** | `compose/media/.env`, created by `./homelab bootstrap` |
| **Apps** | Jellyfin, Shoko Server, Seerr |

Addresses below use `127.0.0.1`, which means this machine only. To reach an app from other devices, set the bind addresses (`JELLYFIN_BIND_IP`, `HOST_BIND_IP`) in `compose/media/.env` to the server's LAN IP and start the project again.

Every app below also has its own page, in a folder next to this file (those folders hold documentation only).

## Jellyfin
*Media server* · container `jellyfin` · [own page](jellyfin/info.md)

<!-- app -->
Jellyfin is a free, open-source media server. It scans your folders of films, series, music and photos, adds posters and descriptions, and streams them to apps on phones, TVs, game consoles and web browsers. There is no company account, no subscription and no tracking.

- **In this kit:** It reads your library from `data/media/` (`movies`, `tv`, `anime`, `music`), mounted read-only, so Jellyfin can never change or delete your files. It uses an NVIDIA GPU for transcoding when the host has one and the CPU otherwise (`docs/NVIDIA.md`). Anime appears through the Shokofin plugin, which you install from inside Jellyfin.
- **Open it:** <http://127.0.0.1:8096>
- **Your data:** `appdata/jellyfin/` holds the settings and the library database. `appdata/jellyfin/cache/` is rebuildable and not backed up. UDP port 7359 lets apps on your network discover the server.
- **Learn more:** [jellyfin.org](https://jellyfin.org)
<!-- /app -->

## Shoko Server
*Anime collection manager* · container `shoko` · [own page](shoko/info.md)

<!-- app -->
Shoko Server recognises anime files, matches them with AniDB and other databases, and keeps the collection organised by series, episode and release group, even when the file names are messy.

- **In this kit:** It has read-write access to `data/media/` because it manages the anime folders; Jellyfin only reads. Jellyfin shows Shoko's organisation through the Shokofin plugin.
- **Open it:** <http://127.0.0.1:8111>
- **Your data:** `appdata/shoko/` holds the Shoko database and settings.
- **Learn more:** [shokoanime.com](https://shokoanime.com)
<!-- /app -->

## Seerr
*Request manager* · container `seerr` · [own page](seerr/info.md)

<!-- app -->
Seerr lets the people you share your server with browse what is available and request films or series they would like to watch. It works with Jellyfin, Plex and Emby, and is the unified successor of Overseerr and Jellyseerr.

- **In this kit:** After the first start, connect it to Jellyfin, then to Sonarr and Radarr (the `downloads` project) so approved requests are fetched automatically.
- **Open it:** <http://127.0.0.1:5055>
- **Your data:** `appdata/seerr/` holds the settings and request history.
- **Learn more:** [docs.seerr.dev](https://docs.seerr.dev/)
<!-- /app -->

## How the apps fit together

Shoko organises the anime folder, Jellyfin plays everything, people ask for more in Seerr, Sonarr and Radarr (from `downloads`) fetch it, and Shoko and Jellyfin pick it up. The full workflow is in `docs/MEDIA-WORKFLOWS.md`.

## Good to know

- Jellyfin and Silo (`silo`) can both serve your library; run one or both, they use different ports.
- The shared `media` network that Multi-Scrobbler and Yamtrack use to reach Jellyfin is created by `./homelab bootstrap`.

## More

- [README](../../README.md): how to install and run the whole kit.
- [docs/MEDIA-WORKFLOWS.md](../../docs/MEDIA-WORKFLOWS.md)
- [docs/NVIDIA.md](../../docs/NVIDIA.md)
