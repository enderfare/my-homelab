# Gluetun

> VPN client. Part of the **Downloads: Sonarr, Radarr, Prowlarr, Bazarr, Gluetun and qBittorrent** project.

| | |
|---|---|
| **App** | Gluetun |
| **Container** | `gluetun` |
| **Project** | [`downloads`](../info.md): Sonarr, Radarr, Prowlarr, Bazarr, Gluetun, qBittorrent |
| **Start it** | `./homelab up downloads` (starts the whole project) |
| **Settings** | `compose/downloads/.env`, created by `./homelab bootstrap` |

Addresses below use `127.0.0.1`, which means this machine only. To reach an app from other devices, set `HOST_BIND_IP` in `compose/downloads/.env` to the server's LAN IP and start the project again.

<!-- app -->
Gluetun is a small VPN client for containers with a built-in firewall kill switch. It connects to your VPN provider and lets other containers use that connection.

- **In this kit:** qBittorrent runs inside Gluetun's network, so torrent traffic can only leave through the VPN and stops completely if the VPN drops. Gluetun publishes qBittorrent's web UI on port 8080. It needs your VPN provider and credentials in `compose/downloads/.env` before it can start.
- **Open it:** Port 8080 on this machine is qBittorrent's web interface, served through Gluetun: <http://127.0.0.1:8080>
- **Your data:** Nothing to keep: Gluetun stores no data of its own.
- **Learn more:** [github.com/qdm12/gluetun](https://github.com/qdm12/gluetun)
<!-- /app -->

## Other apps in this project

- [Sonarr](../sonarr/info.md): TV series manager
- [Radarr](../radarr/info.md): Movie manager
- [Prowlarr](../prowlarr/info.md): Indexer manager
- [Bazarr](../bazarr/info.md): Subtitle manager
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
