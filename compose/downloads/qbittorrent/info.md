# qBittorrent

> Torrent client. Part of the **Downloads: Sonarr, Radarr, Prowlarr, Bazarr, Gluetun and qBittorrent** project.

| | |
|---|---|
| **App** | qBittorrent |
| **Container** | `qbittorrent` |
| **Project** | [`downloads`](../info.md): Sonarr, Radarr, Prowlarr, Bazarr, Gluetun, qBittorrent |
| **Start it** | `./homelab up downloads` (starts the whole project) |
| **Settings** | `compose/downloads/.env`, created by `./homelab bootstrap` |

<!-- app -->
qBittorrent is a free BitTorrent client with a web interface. Sonarr and Radarr send it downloads, and you can also use it directly.

- **In this kit:** It has no network of its own: it shares Gluetun's, so its web interface is reached through Gluetun's port, and other containers reach it at `gluetun:8080`. Downloads go to `data/downloads/`.
- **Open it:** It has no port of its own; Gluetun publishes it: <http://127.0.0.1:8080>
- **Your data:** `appdata/qbittorrent/` holds the settings; downloads are in `data/downloads/`.
- **Learn more:** [qbittorrent.org](https://www.qbittorrent.org)
<!-- /app -->

## Other apps in this project

- [Sonarr](../sonarr/info.md): TV series manager
- [Radarr](../radarr/info.md): Movie manager
- [Prowlarr](../prowlarr/info.md): Indexer manager
- [Bazarr](../bazarr/info.md): Subtitle manager
- [Gluetun](../gluetun/info.md): VPN client

## Good to know

- **Needs VPN credentials first.** `./homelab up downloads` refuses to start while `compose/downloads/.env` still contains `REPLACE_WITH_...` placeholders.
- Only download content you have the right to download. You are responsible for how you use these tools.
- Seanime (`seanime`) can use this qBittorrent as well.

## More

- [Project overview](../info.md): every app in this project.
- [README](../../../README.md): how to install and run the whole kit.
- [docs/MEDIA-WORKFLOWS.md](../../../docs/MEDIA-WORKFLOWS.md)
- [docs/SECURITY.md](../../../docs/SECURITY.md)
