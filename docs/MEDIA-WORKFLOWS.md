# Media workflows

## Anime and Shoko

Shokofin is installed as a Jellyfin plugin, not a container. Jellyfin and Shoko both see files at `/media`. Decide which tool owns renaming/moving; do not let Shoko, Sonarr and Tdarr all modify the same files concurrently.

## Downloads

qBittorrent shares Gluetun's network namespace. In Sonarr/Radarr, configure the download client host as `gluetun`, port `8080`. Configure valid credentials/provider in `compose/downloads/.env` before starting. Verify the public IP from within the qBittorrent/ Gluetun network and test behavior when the VPN container stops. Configure port forwarding for inbound peer connections only if supported and correctly handled by your VPN provider.

## Tdarr staging workflow

1. Add `/media` as a read-only source library.
2. Configure Tdarr output to `/staging`.
3. Start with a small copy/test library and one worker.
4. Check video/audio streams, subtitle tracks, language tags, chapters, HDR/Dolby Vision behavior and file naming.
5. Review output manually and promote accepted files to the live library only after verifying playback.
6. Back up or retain originals until the new files are validated.

Anime collections can have unusual subtitle, audio and chapter layouts; avoid aggressive conversion rules until tested.
