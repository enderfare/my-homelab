# Dockge

> Compose project manager. Part of the **Management: Dockge and Homepage** project.

| | |
|---|---|
| **App** | Dockge |
| **Container** | `dockge` |
| **Project** | [`management`](../info.md): Dockge, Homepage |
| **Start it** | `./homelab up management` (starts the whole project) |
| **Settings** | `compose/management/.env`, created by `./homelab bootstrap` |

Addresses below use `127.0.0.1`, which means this machine only. To reach an app from other devices, set `HOST_BIND_IP` in `compose/management/.env` to the server's LAN IP and start the project again.

<!-- app -->
Dockge is a web interface for Docker Compose: see every project, start, stop and update it, edit its compose file and read its logs.

- **In this kit:** It has full control of Docker, which is as powerful as root on the host, so it binds to localhost and is kept off the shared network. It sees this repository at its real path (`HOMELAB_ROOT`), so projects deployed from it match `./homelab up`, except that they do not read the digest locks in `locks/` or the GPU overlay.
- **Open it:** <http://127.0.0.1:5001>
- **Your data:** `appdata/dockge/` holds its settings.
- **Learn more:** [github.com/louislam/dockge](https://github.com/louislam/dockge)
<!-- /app -->

## Other apps in this project

- [Homepage](../homepage/info.md): Dashboard

## Good to know

- Dockge is the one web interface here that can control every container: do not expose it.

## More

- [Project overview](../info.md): every app in this project.
- [README](../../../README.md): how to install and run the whole kit.
- [docs/ARCHITECTURE.md](../../../docs/ARCHITECTURE.md)
- [docs/SECURITY.md](../../../docs/SECURITY.md)
