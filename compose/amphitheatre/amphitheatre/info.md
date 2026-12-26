# Amphitheatre

> Hangout rooms. Part of the **Amphitheatre: movie-night rooms** project.

| | |
|---|---|
| **App** | Amphitheatre |
| **Container** | `amphitheatre-app` |
| **Project** | [`amphitheatre`](../info.md): Amphitheatre |
| **Start it** | `./homelab up amphitheatre` (starts the whole project) |
| **Settings** | `compose/amphitheatre/.env`, created by `./homelab bootstrap` |

Addresses below use `127.0.0.1`, which means this machine only. To reach an app from other devices, set `AMPHITHEATRE_BIND_IP` in `compose/amphitheatre/.env` to the server's LAN IP and start the project again.

<!-- app -->
Amphitheatre is a private online room for you and your friends: text chat, voice, camera and screen sharing, with no sign-up and no ads, running on your own server. It does not provide movies; share a screen or use Jellyfin.

- **In this kit:** This is a LAN-first setup: set `AMPHITHEATRE_BIND_IP` to the server's LAN IP. It does not include the optional OvenMediaEngine live-stream stage or public HTTPS. Browsers only allow the microphone, camera and screen capture on HTTPS or localhost, so from other devices over plain `http://` those may be blocked (`docs/MOVIE-NIGHT.md`).
- **Open it:**
  - Web interface: <http://127.0.0.1:3005>
  - Operator console (localhost only, keep it private): <http://127.0.0.1:3006>
- **Your data:** `appdata/amphitheatre/data/` holds its small database.
- **Learn more:** [github.com/simstm/amphitheatre](https://github.com/simstm/amphitheatre)
<!-- /app -->

## Other apps in this project

- [LiveKit](../livekit/info.md): supporting service
- [Valkey](../valkey/info.md): supporting service

## Good to know

- Do not expose this directly to the internet; use upstream's HTTPS deployment for remote friends.

## More

- [Project overview](../info.md): every app in this project.
- [README](../../../README.md): how to install and run the whole kit.
- [docs/MOVIE-NIGHT.md](../../../docs/MOVIE-NIGHT.md)
