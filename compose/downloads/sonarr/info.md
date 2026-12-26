# Sonarr

> TV series manager. Part of the **Downloads: Sonarr, Radarr, Prowlarr, Bazarr, Gluetun and qBittorrent** project.

| | |
|---|---|
| **App** | Sonarr |
| **Container** | `sonarr` |
| **Project** | [`downloads`](../info.md): Sonarr, Radarr, Prowlarr, Bazarr, Gluetun, qBittorrent |
| **Start it** | `./homelab up downloads` (starts the whole project) |
| **Settings** | `compose/downloads/.env`, created by `./homelab bootstrap` |

Addresses below use `127.0.0.1`, which means this machine only. To reach an app from other devices, set `HOST_BIND_IP` in `compose/downloads/.env` to the server's LAN IP and start the project again.

<!-- app -->
Sonarr keeps track of the TV series you want. It watches for new episodes, asks qBittorrent to download them, then renames and files them in your library.

- **In this kit:** It uses the same `/data` layout as qBittorrent, so finished downloads can be hard-linked into `data/media/tv` instead of copied.
- **Open it:** <http://127.0.0.1:8989>
- **Your data:** `appdata/sonarr/` holds the settings and series database.
- **Learn more:** [sonarr.tv](https://sonarr.tv)
<!-- /app -->

## Other apps in this project

- [Radarr](../radarr/info.md): Movie manager
- [Prowlarr](../prowlarr/info.md): Indexer manager
- [Bazarr](../bazarr/info.md): Subtitle manager
- [Gluetun](../gluetun/info.md): VPN client
- [qBittorrent](../qbittorrent/info.md): Torrent client

## Good to know

- **Needs VPN credentials first.** `./homelab up downloads` refuses to start while `compose/downloads/.env` still contains `REPLACE_WITH_...` placeholders.
- Only download content you have the right to download. You are responsible for how you use these tools.
- Seanime (`seanime`) can use this qBittorrent as well.

## More

- [Project overview](../info.md): every app in this project.
- [README](../../../README.md): how to install and run the whole kit.
- [docs/MEDIA-WORKFLOWS.md](../../../docs/MEDIA-WORKFLOWS.md)
- [docs/SECURITY.md](../../../docs/SECURITY.md)
