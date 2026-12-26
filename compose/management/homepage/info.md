# Homepage

> Dashboard. Part of the **Management: Dockge and Homepage** project.

| | |
|---|---|
| **App** | Homepage |
| **Container** | `homepage` |
| **Project** | [`management`](../info.md): Dockge, Homepage |
| **Start it** | `./homelab up management` (starts the whole project) |
| **Settings** | `compose/management/.env`, created by `./homelab bootstrap` |

Addresses below use `127.0.0.1`, which means this machine only. To reach an app from other devices, set `HOST_BIND_IP` in `compose/management/.env` to the server's LAN IP and start the project again.

<!-- app -->
Homepage is a customisable start page. It shows a tile for every app, so you never have to remember ports, and can show live information from many of them.

- **In this kit:** The tiles live in `appdata/homepage/config/services.yaml`, created from `config/homepage/`; `./homelab install` fills in your server's address. Tiles for projects you did not deploy simply stay unused. `HOMEPAGE_ALLOWED_HOSTS` must list the address you open it with.
- **Open it:** <http://127.0.0.1:3001>
- **Your data:** `appdata/homepage/config/` holds the tile and layout files.
- **Learn more:** [gethomepage.dev](https://gethomepage.dev)
<!-- /app -->

## Other apps in this project

- [Dockge](../dockge/info.md): Compose project manager

## Good to know

- Dockge is the one web interface here that can control every container: do not expose it.

## More

- [Project overview](../info.md): every app in this project.
- [README](../../../README.md): how to install and run the whole kit.
- [docs/ARCHITECTURE.md](../../../docs/ARCHITECTURE.md)
- [docs/SECURITY.md](../../../docs/SECURITY.md)
