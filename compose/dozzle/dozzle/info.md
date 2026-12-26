# Dozzle

> Log viewer. Part of the **Dozzle: live container logs** project.

| | |
|---|---|
| **App** | Dozzle |
| **Container** | `dozzle` |
| **Project** | [`dozzle`](../info.md): Dozzle |
| **Start it** | `./homelab up dozzle` (starts the whole project) |
| **Settings** | `compose/dozzle/.env`, created by `./homelab bootstrap` |

Addresses below use `127.0.0.1`, which means this machine only. To reach an app from other devices, set `HOST_BIND_IP` in `compose/dozzle/.env` to the server's LAN IP and start the project again.

<!-- app -->
Dozzle is a lightweight web application for watching Docker container logs live, with search and filtering. It does not store any logs itself.

- **In this kit:** It reads logs through a restricted Docker socket proxy (the other container in this project), never through the Docker socket directly, and is not on the shared network. Logs can contain secrets, so it binds to localhost; enable its login (`DOZZLE_AUTH_PROVIDER=simple`) before exposing it.
- **Open it:** <http://127.0.0.1:8084>
- **Your data:** `appdata/dozzle/` holds its small settings file and, if you enable the login, `users.yml`.
- **Learn more:** [dozzle.dev](https://dozzle.dev)
<!-- /app -->

## Other apps in this project

- [Docker socket proxy](../docker-socket-proxy/info.md): supporting service

## Good to know

- Start and stop buttons and shell access stay off, and the proxy would refuse them anyway.

## More

- [Project overview](../info.md): every app in this project.
- [README](../../../README.md): how to install and run the whole kit.
- [docs/LOGS-AND-HOST-STATS.md](../../../docs/LOGS-AND-HOST-STATS.md)
- [docs/ARCHITECTURE.md](../../../docs/ARCHITECTURE.md)
