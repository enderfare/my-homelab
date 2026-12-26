# LiveKit

> Supporting service for Amphitheatre, in the `amphitheatre` project.

| | |
|---|---|
| **Service** | LiveKit |
| **Container** | `amphitheatre-livekit` |
| **Project** | [`amphitheatre`](../info.md): Amphitheatre |
| **Start it** | `./homelab up amphitheatre` (starts the whole project) |
| **Settings** | `compose/amphitheatre/.env`, created by `./homelab bootstrap` |

<!-- app -->
An open-source real-time audio and video (WebRTC) server that carries the voice, camera and screen sharing. TCP 7880 is its signalling and API, TCP 7881 a media fallback and UDP 7882 the media itself; open these on your LAN firewall. It advertises the server's LAN IP for media, which follows `AMPHITHEATRE_BIND_IP`. [livekit.io](https://livekit.io)
<!-- /app -->

## Other apps in this project

- [Amphitheatre](../amphitheatre/info.md): Hangout rooms
- [Valkey](../valkey/info.md): supporting service

## Good to know

- Do not expose this directly to the internet; use upstream's HTTPS deployment for remote friends.

## More

- [Project overview](../info.md): every app in this project.
- [README](../../../README.md): how to install and run the whole kit.
- [docs/MOVIE-NIGHT.md](../../../docs/MOVIE-NIGHT.md)
