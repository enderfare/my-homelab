# Management: Dockge and Homepage

> A start page for every app, and a web interface for managing the Docker Compose projects.

| | |
|---|---|
| **Project** | `management` |
| **Start it** | `./homelab up management` |
| **Settings** | `compose/management/.env`, created by `./homelab bootstrap` |
| **Apps** | Dockge, Homepage |

Addresses below use `127.0.0.1`, which means this machine only. To reach an app from other devices, set `HOST_BIND_IP` in `compose/management/.env` to the server's LAN IP and start the project again.

Every app below also has its own page, in a folder next to this file (those folders hold documentation only).

## Dockge
*Compose project manager* · container `dockge` · [own page](dockge/info.md)

<!-- app -->
Dockge is a web interface for Docker Compose: see every project, start, stop and update it, edit its compose file and read its logs.

- **In this kit:** It has full control of Docker, which is as powerful as root on the host, so it binds to localhost and is kept off the shared network. It sees this repository at its real path (`HOMELAB_ROOT`), so projects deployed from it match `./homelab up`, except that they do not read the digest locks in `locks/` or the GPU overlay.
- **Open it:** <http://127.0.0.1:5001>
- **Your data:** `appdata/dockge/` holds its settings.
- **Learn more:** [github.com/louislam/dockge](https://github.com/louislam/dockge)
<!-- /app -->

## Homepage
*Dashboard* · container `homepage` · [own page](homepage/info.md)

<!-- app -->
Homepage is a customisable start page. It shows a tile for every app, so you never have to remember ports, and can show live information from many of them.

- **In this kit:** The tiles live in `appdata/homepage/config/services.yaml`, created from `config/homepage/`; `./homelab install` fills in your server's address. Tiles for projects you did not deploy simply stay unused. `HOMEPAGE_ALLOWED_HOSTS` must list the address you open it with.
- **Open it:** <http://127.0.0.1:3001>
- **Your data:** `appdata/homepage/config/` holds the tile and layout files.
- **Learn more:** [gethomepage.dev](https://gethomepage.dev)
<!-- /app -->

## Good to know

- Dockge is the one web interface here that can control every container: do not expose it.

## More

- [README](../../README.md): how to install and run the whole kit.
- [docs/ARCHITECTURE.md](../../docs/ARCHITECTURE.md)
- [docs/SECURITY.md](../../docs/SECURITY.md)
