# Amphitheatre: movie-night rooms

> Private rooms for you and your friends with text chat, voice, camera and screen sharing.

| | |
|---|---|
| **Project** | `amphitheatre` |
| **Start it** | `./homelab up amphitheatre` |
| **Settings** | `compose/amphitheatre/.env`, created by `./homelab bootstrap` |
| **Apps** | Amphitheatre |

Addresses below use `127.0.0.1`, which means this machine only. To reach an app from other devices, set `AMPHITHEATRE_BIND_IP` in `compose/amphitheatre/.env` to the server's LAN IP and start the project again.

Every app below also has its own page, in a folder next to this file (those folders hold documentation only).

## Amphitheatre
*Hangout rooms* · container `amphitheatre-app` · [own page](amphitheatre/info.md)

<!-- app -->
Amphitheatre is a private online room for you and your friends: text chat, voice, camera and screen sharing, with no sign-up and no ads, running on your own server. It does not provide movies; share a screen or use Jellyfin.

- **In this kit:** This is a LAN-first setup: set `AMPHITHEATRE_BIND_IP` to the server's LAN IP. It does not include the optional OvenMediaEngine live-stream stage or public HTTPS. Browsers only allow the microphone, camera and screen capture on HTTPS or localhost, so from other devices over plain `http://` those may be blocked (`docs/MOVIE-NIGHT.md`).
- **Open it:**
  - Web interface: <http://127.0.0.1:3005>
  - Operator console (localhost only, keep it private): <http://127.0.0.1:3006>
- **Your data:** `appdata/amphitheatre/data/` holds its small database.
- **Learn more:** [github.com/simstm/amphitheatre](https://github.com/simstm/amphitheatre)
<!-- /app -->

## Supporting services

- **LiveKit** (container `amphitheatre-livekit`, [own page](livekit/info.md)): An open-source real-time audio and video (WebRTC) server that carries the voice, camera and screen sharing. TCP 7880 is its signalling and API, TCP 7881 a media fallback and UDP 7882 the media itself; open these on your LAN firewall. It advertises the server's LAN IP for media, which follows `AMPHITHEATRE_BIND_IP`. [livekit.io](https://livekit.io)
- **Valkey** (container `amphitheatre-valkey`, [own page](valkey/info.md)): An open-source, Redis-compatible data store that Amphitheatre uses internally. Nothing to configure. [valkey.io](https://valkey.io)

## Good to know

- Do not expose this directly to the internet; use upstream's HTTPS deployment for remote friends.

## More

- [README](../../README.md): how to install and run the whole kit.
- [docs/MOVIE-NIGHT.md](../../docs/MOVIE-NIGHT.md)
