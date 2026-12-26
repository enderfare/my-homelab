# Docker socket proxy

> Supporting service for Dozzle, in the `dozzle` project.

| | |
|---|---|
| **Service** | Docker socket proxy |
| **Container** | `dozzle-socket-proxy` |
| **Project** | [`dozzle`](../info.md): Dozzle |
| **Start it** | `./homelab up dozzle` (starts the whole project) |
| **Settings** | `compose/dozzle/.env`, created by `./homelab bootstrap` |

<!-- app -->
The only container that holds the Docker socket. It allows only read-only requests for containers and info, and sits on a private network with no internet access that only Dozzle shares. [github.com/Tecnativa/docker-socket-proxy](https://github.com/Tecnativa/docker-socket-proxy)
<!-- /app -->

## Other apps in this project

- [Dozzle](../dozzle/info.md): Log viewer

## Good to know

- Start and stop buttons and shell access stay off, and the proxy would refuse them anyway.

## More

- [Project overview](../info.md): every app in this project.
- [README](../../../README.md): how to install and run the whole kit.
- [docs/LOGS-AND-HOST-STATS.md](../../../docs/LOGS-AND-HOST-STATS.md)
- [docs/ARCHITECTURE.md](../../../docs/ARCHITECTURE.md)
