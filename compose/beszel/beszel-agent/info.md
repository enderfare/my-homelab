# Beszel agent

> Statistics collector. Part of the **Beszel: host and container statistics** project.

| | |
|---|---|
| **App** | Beszel agent |
| **Container** | `beszel-agent` |
| **Project** | [`beszel`](../info.md): Beszel hub, Beszel agent |
| **Start it** | `./homelab up beszel` (starts the whole project) |
| **Settings** | `compose/beszel/.env`, created by `./homelab bootstrap` |

<!-- app -->
The agent runs on the machine being monitored and reports CPU, memory, disk and per-container statistics to the hub.

- **In this kit:** It has no published port and sits on a private network shared only with the hub and the proxy; the hub connects to it over SSH. The `data/` disk is reported through an empty `data/.beszel` folder, so the agent never sees your files. Its network graph shows the container's interface, not the host's.
- **Your data:** `appdata/beszel/agent/` holds its small state file; `appdata/beszel/agent-key/` holds the hub's public key.
- **Learn more:** [beszel.dev](https://beszel.dev)
<!-- /app -->

## Other apps in this project

- [Beszel hub](../beszel-hub/info.md): Dashboard and database
- [Docker socket proxy](../docker-socket-proxy/info.md): supporting service

## Good to know

- Do not create a `config.yml` in `appdata/beszel/hub/` unless you want that file to be the source of truth: the hub deletes systems that are not listed in it.
- Uptime Kuma cannot reach Beszel by design; Beszel can alert you when its agent stops reporting.

## More

- [Project overview](../info.md): every app in this project.
- [README](../../../README.md): how to install and run the whole kit.
- [docs/LOGS-AND-HOST-STATS.md](../../../docs/LOGS-AND-HOST-STATS.md)
- [docs/ARCHITECTURE.md](../../../docs/ARCHITECTURE.md)
