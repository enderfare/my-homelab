# Shoko Server

> Anime collection manager. Part of the **Media: Jellyfin, Shoko and Seerr** project.

| | |
|---|---|
| **App** | Shoko Server |
| **Container** | `shoko` |
| **Project** | [`media`](../info.md): Jellyfin, Shoko Server, Seerr |
| **Start it** | `./homelab up media` (starts the whole project) |
| **Settings** | `compose/media/.env`, created by `./homelab bootstrap` |

Addresses below use `127.0.0.1`, which means this machine only. To reach an app from other devices, set `HOST_BIND_IP` in `compose/media/.env` to the server's LAN IP and start the project again.

<!-- app -->
Shoko Server recognises anime files, matches them with AniDB and other databases, and keeps the collection organised by series, episode and release group, even when the file names are messy.

- **In this kit:** It has read-write access to `data/media/` because it manages the anime folders; Jellyfin only reads. Jellyfin shows Shoko's organisation through the Shokofin plugin.
- **Open it:** <http://127.0.0.1:8111>
- **Your data:** `appdata/shoko/` holds the Shoko database and settings.
- **Learn more:** [shokoanime.com](https://shokoanime.com)
<!-- /app -->

## Other apps in this project

- [Jellyfin](../jellyfin/info.md): Media server
- [Seerr](../seerr/info.md): Request manager

## How the apps fit together

Shoko organises the anime folder, Jellyfin plays everything, people ask for more in Seerr, Sonarr and Radarr (from `downloads`) fetch it, and Shoko and Jellyfin pick it up. The full workflow is in `docs/MEDIA-WORKFLOWS.md`.

## Good to know

- Jellyfin and Silo (`silo`) can both serve your library; run one or both, they use different ports.
- The shared `media` network that Multi-Scrobbler and Yamtrack use to reach Jellyfin is created by `./homelab bootstrap`.

## More

- [Project overview](../info.md): every app in this project.
- [README](../../../README.md): how to install and run the whole kit.
- [docs/MEDIA-WORKFLOWS.md](../../../docs/MEDIA-WORKFLOWS.md)
- [docs/NVIDIA.md](../../../docs/NVIDIA.md)
