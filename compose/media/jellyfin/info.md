# Jellyfin

> Media server. Part of the **Media: Jellyfin, Shoko and Seerr** project.

| | |
|---|---|
| **App** | Jellyfin |
| **Container** | `jellyfin` |
| **Project** | [`media`](../info.md): Jellyfin, Shoko Server, Seerr |
| **Start it** | `./homelab up media` (starts the whole project) |
| **Settings** | `compose/media/.env`, created by `./homelab bootstrap` |

Addresses below use `127.0.0.1`, which means this machine only. To reach an app from other devices, set `JELLYFIN_BIND_IP` in `compose/media/.env` to the server's LAN IP and start the project again.

<!-- app -->
Jellyfin is a free, open-source media server. It scans your folders of films, series, music and photos, adds posters and descriptions, and streams them to apps on phones, TVs, game consoles and web browsers. There is no company account, no subscription and no tracking.

- **In this kit:** It reads your library from `data/media/` (`movies`, `tv`, `anime`, `music`), mounted read-only, so Jellyfin can never change or delete your files. It uses an NVIDIA GPU for transcoding when the host has one and the CPU otherwise (`docs/NVIDIA.md`). Anime appears through the Shokofin plugin, which you install from inside Jellyfin.
- **Open it:** <http://127.0.0.1:8096>
- **Your data:** `appdata/jellyfin/` holds the settings and the library database. `appdata/jellyfin/cache/` is rebuildable and not backed up. UDP port 7359 lets apps on your network discover the server.
- **Learn more:** [jellyfin.org](https://jellyfin.org)
<!-- /app -->

## Other apps in this project

- [Shoko Server](../shoko/info.md): Anime collection manager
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
