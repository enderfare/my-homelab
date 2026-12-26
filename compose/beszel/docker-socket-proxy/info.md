# Docker socket proxy

> Supporting service for Beszel hub, Beszel agent, in the `beszel` project.

| | |
|---|---|
| **Service** | Docker socket proxy |
| **Container** | `beszel-socket-proxy` |
| **Project** | [`beszel`](../info.md): Beszel hub, Beszel agent |
| **Start it** | `./homelab up beszel` (starts the whole project) |
| **Settings** | `compose/beszel/.env`, created by `./homelab bootstrap` |

<!-- app -->
The only container that holds the Docker socket. It allows only read-only requests for containers, images and info, on a private network shared only with the agent and the hub. [github.com/Tecnativa/docker-socket-proxy](https://github.com/Tecnativa/docker-socket-proxy)
<!-- /app -->

## Other apps in this project

- [Beszel hub](../beszel-hub/info.md): Dashboard and database
- [Beszel agent](../beszel-agent/info.md): Statistics collector

## Good to know

- Do not create a `config.yml` in `appdata/beszel/hub/` unless you want that file to be the source of truth: the hub deletes systems that are not listed in it.
- Uptime Kuma cannot reach Beszel by design; Beszel can alert you when its agent stops reporting.

## More

- [Project overview](../info.md): every app in this project.
- [README](../../../README.md): how to install and run the whole kit.
- [docs/LOGS-AND-HOST-STATS.md](../../../docs/LOGS-AND-HOST-STATS.md)
- [docs/ARCHITECTURE.md](../../../docs/ARCHITECTURE.md)
