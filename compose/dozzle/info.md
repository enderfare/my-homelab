# Dozzle: live container logs

> Read the logs of any container in your browser, in real time.

| | |
|---|---|
| **Project** | `dozzle` |
| **Start it** | `./homelab up dozzle` |
| **Settings** | `compose/dozzle/.env`, created by `./homelab bootstrap` |
| **Apps** | Dozzle |

Addresses below use `127.0.0.1`, which means this machine only. To reach an app from other devices, set `HOST_BIND_IP` in `compose/dozzle/.env` to the server's LAN IP and start the project again.

Every app below also has its own page, in a folder next to this file (those folders hold documentation only).

## Dozzle
*Log viewer* · container `dozzle` · [own page](dozzle/info.md)

<!-- app -->
Dozzle is a lightweight web application for watching Docker container logs live, with search and filtering. It does not store any logs itself.

- **In this kit:** It reads logs through a restricted Docker socket proxy (the other container in this project), never through the Docker socket directly, and is not on the shared network. Logs can contain secrets, so it binds to localhost; enable its login (`DOZZLE_AUTH_PROVIDER=simple`) before exposing it.
- **Open it:** <http://127.0.0.1:8084>
- **Your data:** `appdata/dozzle/` holds its small settings file and, if you enable the login, `users.yml`.
- **Learn more:** [dozzle.dev](https://dozzle.dev)
<!-- /app -->

## Supporting services

- **Docker socket proxy** (container `dozzle-socket-proxy`, [own page](docker-socket-proxy/info.md)): The only container that holds the Docker socket. It allows only read-only requests for containers and info, and sits on a private network with no internet access that only Dozzle shares. [github.com/Tecnativa/docker-socket-proxy](https://github.com/Tecnativa/docker-socket-proxy)

## Good to know

- Start and stop buttons and shell access stay off, and the proxy would refuse them anyway.

## More

- [README](../../README.md): how to install and run the whole kit.
- [docs/LOGS-AND-HOST-STATS.md](../../docs/LOGS-AND-HOST-STATS.md)
- [docs/ARCHITECTURE.md](../../docs/ARCHITECTURE.md)
