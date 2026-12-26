# Valkey

> Supporting service for Amphitheatre, in the `amphitheatre` project.

| | |
|---|---|
| **Service** | Valkey |
| **Container** | `amphitheatre-valkey` |
| **Project** | [`amphitheatre`](../info.md): Amphitheatre |
| **Start it** | `./homelab up amphitheatre` (starts the whole project) |
| **Settings** | `compose/amphitheatre/.env`, created by `./homelab bootstrap` |

<!-- app -->
An open-source, Redis-compatible data store that Amphitheatre uses internally. Nothing to configure. [valkey.io](https://valkey.io)
<!-- /app -->

## Other apps in this project

- [Amphitheatre](../amphitheatre/info.md): Hangout rooms
- [LiveKit](../livekit/info.md): supporting service

## Good to know

- Do not expose this directly to the internet; use upstream's HTTPS deployment for remote friends.

## More

- [Project overview](../info.md): every app in this project.
- [README](../../../README.md): how to install and run the whole kit.
- [docs/MOVIE-NIGHT.md](../../../docs/MOVIE-NIGHT.md)
