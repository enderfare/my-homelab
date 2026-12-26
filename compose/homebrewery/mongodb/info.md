# MongoDB

> Supporting service for Homebrewery, in the `homebrewery` project.

| | |
|---|---|
| **Service** | MongoDB |
| **Container** | `homebrewery-mongodb` |
| **Project** | [`homebrewery`](../info.md): Homebrewery |
| **Start it** | `./homelab up homebrewery` (starts the whole project) |
| **Settings** | `compose/homebrewery/.env`, created by `./homelab bootstrap` |

<!-- app -->
The document database where Homebrewery stores brews. Internal only. MongoDB 8 needs a CPU with AVX instructions (`./homelab doctor` warns if yours lacks it). [mongodb.com](https://www.mongodb.com)
<!-- /app -->

## Other apps in this project

- [Homebrewery](../homebrewery/info.md): Document editor

## Good to know

- If you open it from another device, keep `HOMEBREWERY_PORT` and the `host` that `./homelab install-homebrewery` writes in sync.

## More

- [Project overview](../info.md): every app in this project.
- [README](../../../README.md): how to install and run the whole kit.
- [docs/CONFIGURATION.md](../../../docs/CONFIGURATION.md)
