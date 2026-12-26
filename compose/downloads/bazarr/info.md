# Bazarr

> Subtitle manager. Part of the **Downloads: Sonarr, Radarr, Prowlarr, Bazarr, Gluetun and qBittorrent** project.

| | |
|---|---|
| **App** | Bazarr |
| **Container** | `bazarr` |
| **Project** | [`downloads`](../info.md): Sonarr, Radarr, Prowlarr, Bazarr, Gluetun, qBittorrent |
| **Start it** | `./homelab up downloads` (starts the whole project) |
| **Settings** | `compose/downloads/.env`, created by `./homelab bootstrap` |

Addresses below use `127.0.0.1`, which means this machine only. To reach an app from other devices, set `HOST_BIND_IP` in `compose/downloads/.env` to the server's LAN IP and start the project again.

<!-- app -->
Bazarr works alongside Sonarr and Radarr: it finds missing subtitles for the episodes and films they manage and downloads them.

- **In this kit:** It reads the same `/data` layout, so it can place subtitles next to your media files.
- **Open it:** <http://127.0.0.1:6767>
- **Your data:** `appdata/bazarr/` holds the settings and subtitle history.
- **Learn more:** [bazarr.media](https://www.bazarr.media)
<!-- /app -->

## Other apps in this project

- [Sonarr](../sonarr/info.md): TV series manager
- [Radarr](../radarr/info.md): Movie manager
- [Prowlarr](../prowlarr/info.md): Indexer manager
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
