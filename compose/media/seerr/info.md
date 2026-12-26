# Seerr

> Request manager. Part of the **Media: Jellyfin, Shoko and Seerr** project.

| | |
|---|---|
| **App** | Seerr |
| **Container** | `seerr` |
| **Project** | [`media`](../info.md): Jellyfin, Shoko Server, Seerr |
| **Start it** | `./homelab up media` (starts the whole project) |
| **Settings** | `compose/media/.env`, created by `./homelab bootstrap` |

Addresses below use `127.0.0.1`, which means this machine only. To reach an app from other devices, set `HOST_BIND_IP` in `compose/media/.env` to the server's LAN IP and start the project again.

<!-- app -->
Seerr lets the people you share your server with browse what is available and request films or series they would like to watch. It works with Jellyfin, Plex and Emby, and is the unified successor of Overseerr and Jellyseerr.

- **In this kit:** After the first start, connect it to Jellyfin, then to Sonarr and Radarr (the `downloads` project) so approved requests are fetched automatically.
- **Open it:** <http://127.0.0.1:5055>
- **Your data:** `appdata/seerr/` holds the settings and request history.
- **Learn more:** [docs.seerr.dev](https://docs.seerr.dev/)
<!-- /app -->

## Other apps in this project

- [Jellyfin](../jellyfin/info.md): Media server
- [Shoko Server](../shoko/info.md): Anime collection manager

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
