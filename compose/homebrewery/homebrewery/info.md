# Homebrewery

> Document editor. Part of the **Homebrewery: D&D documents** project.

| | |
|---|---|
| **App** | Homebrewery |
| **Container** | `homebrewery-app` |
| **Project** | [`homebrewery`](../info.md): Homebrewery |
| **Start it** | `./homelab up homebrewery` (starts the whole project) |
| **Settings** | `compose/homebrewery/.env`, created by `./homelab bootstrap` |

Addresses below use `127.0.0.1`, which means this machine only. To reach an app from other devices, set `HOMEBREWERY_BIND_IP` in `compose/homebrewery/.env` to the server's LAN IP and start the project again.

<!-- app -->
The Homebrewery is a tool for making authentic-looking D&D content using Markdown. You write on one side and see the formatted pages on the other, and can print them or save them as PDF.

- **In this kit:** It is built locally from a pinned upstream release: run `./homelab install-homebrewery` once to fetch the source, then `./homelab up homebrewery`. Your brews are stored in a MongoDB container in this project.
- **Open it:** <http://127.0.0.1:8001>
- **Your data:** `appdata/homebrewery/mongo/` holds the brews.
- **Learn more:** [homebrewery.naturalcrit.com](https://homebrewery.naturalcrit.com), [github.com/naturalcrit/homebrewery](https://github.com/naturalcrit/homebrewery)
<!-- /app -->

## Other apps in this project

- [MongoDB](../mongodb/info.md): supporting service

## Good to know

- If you open it from another device, keep `HOMEBREWERY_PORT` and the `host` that `./homelab install-homebrewery` writes in sync.

## More

- [Project overview](../info.md): every app in this project.
- [README](../../../README.md): how to install and run the whole kit.
- [docs/CONFIGURATION.md](../../../docs/CONFIGURATION.md)
