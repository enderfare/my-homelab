# Prowlarr

> Indexer manager. Part of the **Downloads: Sonarr, Radarr, Prowlarr, Bazarr, Gluetun and qBittorrent** project.

| | |
|---|---|
| **App** | Prowlarr |
| **Container** | `prowlarr` |
| **Project** | [`downloads`](../info.md): Sonarr, Radarr, Prowlarr, Bazarr, Gluetun, qBittorrent |
| **Start it** | `./homelab up downloads` (starts the whole project) |
| **Settings** | `compose/downloads/.env`, created by `./homelab bootstrap` |

Addresses below use `127.0.0.1`, which means this machine only. To reach an app from other devices, set `HOST_BIND_IP` in `compose/downloads/.env` to the server's LAN IP and start the project again.

<!-- app -->
Prowlarr keeps the list of places that Sonarr and Radarr search in one spot and syncs it to both, so you set up each source only once.

- **In this kit:** Add your indexers here, then connect Prowlarr to Sonarr and Radarr.
- **Open it:** <http://127.0.0.1:9696>
- **Your data:** `appdata/prowlarr/` holds the settings and indexer list.
- **Learn more:** [prowlarr.com](https://prowlarr.com)
<!-- /app -->

## Other apps in this project

- [Sonarr](../sonarr/info.md): TV series manager
- [Radarr](../radarr/info.md): Movie manager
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
