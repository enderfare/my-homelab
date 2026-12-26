# Downloads: Sonarr, Radarr, Prowlarr, Bazarr, Gluetun and qBittorrent

> Find, fetch, rename and subtitle new TV episodes and films automatically, with all download traffic forced through a VPN.

| | |
|---|---|
| **Project** | `downloads` |
| **Start it** | `./homelab up downloads` |
| **Settings** | `compose/downloads/.env`, created by `./homelab bootstrap` |
| **Apps** | Sonarr, Radarr, Prowlarr, Bazarr, Gluetun, qBittorrent |

Addresses below use `127.0.0.1`, which means this machine only. To reach an app from other devices, set `HOST_BIND_IP` in `compose/downloads/.env` to the server's LAN IP and start the project again.

Every app below also has its own page, in a folder next to this file (those folders hold documentation only).

## Sonarr
*TV series manager* · container `sonarr` · [own page](sonarr/info.md)

<!-- app -->
Sonarr keeps track of the TV series you want. It watches for new episodes, asks qBittorrent to download them, then renames and files them in your library.

- **In this kit:** It uses the same `/data` layout as qBittorrent, so finished downloads can be hard-linked into `data/media/tv` instead of copied.
- **Open it:** <http://127.0.0.1:8989>
- **Your data:** `appdata/sonarr/` holds the settings and series database.
- **Learn more:** [sonarr.tv](https://sonarr.tv)
<!-- /app -->

## Radarr
*Movie manager* · container `radarr` · [own page](radarr/info.md)

<!-- app -->
Radarr does for films what Sonarr does for series: you list the films you want, it finds them, sends the download to qBittorrent, then renames and files the result.

- **In this kit:** Films end up in `data/media/movies`, using the same `/data` layout as qBittorrent.
- **Open it:** <http://127.0.0.1:7878>
- **Your data:** `appdata/radarr/` holds the settings and movie database.
- **Learn more:** [radarr.video](https://radarr.video)
<!-- /app -->

## Prowlarr
*Indexer manager* · container `prowlarr` · [own page](prowlarr/info.md)

<!-- app -->
Prowlarr keeps the list of places that Sonarr and Radarr search in one spot and syncs it to both, so you set up each source only once.

- **In this kit:** Add your indexers here, then connect Prowlarr to Sonarr and Radarr.
- **Open it:** <http://127.0.0.1:9696>
- **Your data:** `appdata/prowlarr/` holds the settings and indexer list.
- **Learn more:** [prowlarr.com](https://prowlarr.com)
<!-- /app -->

## Bazarr
*Subtitle manager* · container `bazarr` · [own page](bazarr/info.md)

<!-- app -->
Bazarr works alongside Sonarr and Radarr: it finds missing subtitles for the episodes and films they manage and downloads them.

- **In this kit:** It reads the same `/data` layout, so it can place subtitles next to your media files.
- **Open it:** <http://127.0.0.1:6767>
- **Your data:** `appdata/bazarr/` holds the settings and subtitle history.
- **Learn more:** [bazarr.media](https://www.bazarr.media)
<!-- /app -->

## Gluetun
*VPN client* · container `gluetun` · [own page](gluetun/info.md)

<!-- app -->
Gluetun is a small VPN client for containers with a built-in firewall kill switch. It connects to your VPN provider and lets other containers use that connection.

- **In this kit:** qBittorrent runs inside Gluetun's network, so torrent traffic can only leave through the VPN and stops completely if the VPN drops. Gluetun publishes qBittorrent's web UI on port 8080. It needs your VPN provider and credentials in `compose/downloads/.env` before it can start.
- **Open it:** Port 8080 on this machine is qBittorrent's web interface, served through Gluetun: <http://127.0.0.1:8080>
- **Your data:** Nothing to keep: Gluetun stores no data of its own.
- **Learn more:** [github.com/qdm12/gluetun](https://github.com/qdm12/gluetun)
<!-- /app -->

## qBittorrent
*Torrent client* · container `qbittorrent` · [own page](qbittorrent/info.md)

<!-- app -->
qBittorrent is a free BitTorrent client with a web interface. Sonarr and Radarr send it downloads, and you can also use it directly.

- **In this kit:** It has no network of its own: it shares Gluetun's, so its web interface is reached through Gluetun's port, and other containers reach it at `gluetun:8080`. Downloads go to `data/downloads/`.
- **Open it:** It has no port of its own; Gluetun publishes it: <http://127.0.0.1:8080>
- **Your data:** `appdata/qbittorrent/` holds the settings; downloads are in `data/downloads/`.
- **Learn more:** [qbittorrent.org](https://www.qbittorrent.org)
<!-- /app -->

## Good to know

- **Needs VPN credentials first.** `./homelab up downloads` refuses to start while `compose/downloads/.env` still contains `REPLACE_WITH_...` placeholders.
- Only download content you have the right to download. You are responsible for how you use these tools.
- Seanime (`seanime`) can use this qBittorrent as well.

## More

- [README](../../README.md): how to install and run the whole kit.
- [docs/MEDIA-WORKFLOWS.md](../../docs/MEDIA-WORKFLOWS.md)
- [docs/SECURITY.md](../../docs/SECURITY.md)
