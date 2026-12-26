# Movie-night chat

This repository includes two independent options; you do not need to run both.

## VoceChat — persistent group chat

Use this when you want a standing group conversation that remains available between movie nights. The server stores its data in `appdata/vocechat/data`. The free community edition is limited to 20 members.

1. Run `./homelab bootstrap`.
2. If friends on the LAN need access, set `VOCECHAT_BIND_IP` in `compose/vocechat/.env` to the homelab server's LAN IP (for example `192.168.1.20`), or enter that IP in `./homelab install`.
3. Run `./homelab up vocechat`.
4. Open `http://SERVER-LAN-IP:3004` from devices on the same network.

## Amphitheatre — temporary hangout rooms

Use this for one-off movie-night rooms. It supports text chat, voice, camera and screen sharing. It does not itself provide licensed movie streaming; use Jellyfin or another authorized playback service separately.

1. Run `./homelab bootstrap`.
2. Set `AMPHITHEATRE_BIND_IP` in `compose/amphitheatre/.env` to the server's LAN IP (or enter it in `./homelab install`). The address browsers use to reach LiveKit and the address LiveKit advertises for media both follow this setting. If you bind to `0.0.0.0`, set `AMPHITHEATRE_NODE_IP` to the LAN IP as well.
3. Run `./homelab up amphitheatre`.
4. Open `http://SERVER-LAN-IP:3005` from clients on the same network.
5. Allow TCP 3005, 7880 and 7881, plus UDP 7882, through the host firewall for the trusted LAN only. The operator console (host port 3006) stays loopback-only; do not expose it.

**Secure-context limit.** Browsers only allow a page to capture the microphone, camera or screen on HTTPS or on `localhost`, and upstream notes that iOS does not play WebRTC over plain HTTP. Over `http://192.168.x.x:3005`, other devices can therefore load the app but voice, camera and screen sharing may be blocked. Either open it from the server itself (`http://localhost:3005`, the default before you set a LAN IP), or put it behind HTTPS with a trusted certificate — see `docs/REMOTE-ACCESS.md` and the upstream [self-hosting guide](https://github.com/simstm/amphitheatre/blob/main/docs/self-hosting.md).

The included Amphitheatre configuration is LAN-first and does not provide public HTTPS. Do not expose it directly to the internet. For remote friends, configure DNS and HTTPS and use upstream's supported Caddy or Traefik deployment. Its optional OBS broadcast stage (OvenMediaEngine) is not included in this minimal profile, so `OME_API_URL` is left empty.

## Backups

The data for both chat services is stored under `appdata/` and is included in the repository's Restic backup path. Configure and test Restic before relying on it.
