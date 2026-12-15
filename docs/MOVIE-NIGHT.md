# Movie-night chat

This repository includes two independent options; you do not need to run both.

## VoceChat — persistent group chat

Use this when you want a standing group conversation that remains available between movie nights. The server stores its data in `appdata/vocechat/data`. The free community edition is limited to 20 members.

1. Run `./homelab bootstrap`.
2. If friends on the LAN need access, edit `compose/vocechat/.env` and set `VOCECHAT_BIND_IP` to the homelab server's LAN IP (for example `192.168.1.20`).
3. Run `./homelab up vocechat`.
4. Open `http://SERVER-LAN-IP:3000` from devices on the same network.

## Amphitheatre — temporary hangout rooms

Use this for one-off movie-night rooms. It supports text chat, voice, camera and screen sharing. It does not itself provide licensed movie streaming; use Jellyfin or another authorized playback service separately.

1. Run `./homelab bootstrap`.
2. Edit `compose/amphitheatre/.env`; set `AMPHITHEATRE_BIND_IP` to the server's LAN IP.
3. Run `./homelab up amphitheatre`.
4. Open `http://SERVER-LAN-IP:3001` from clients on the same network.
5. Allow TCP 3001, 7880 and 7881, plus UDP 7882, through the host firewall for the trusted LAN only. Keep the operator console on 3002 loopback-only.

The included Amphitheatre configuration is LAN-first and does not provide public HTTPS. Do not expose it directly to the internet. For remote friends, follow the upstream [self-hosting guide](https://github.com/simstm/amphitheatre/blob/main/docs/self-hosting.md), configure DNS and HTTPS, and use its supported Caddy or Traefik deployment. Its optional OBS broadcast stage is not included in this minimal profile.

## Backups

The data for both chat services is stored under `appdata/` and is included in the repository's Restic backup path. Configure and test Restic before relying on it.
