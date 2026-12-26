# Beszel: host and container statistics

> A light monitoring dashboard with history and alerts, with nothing to configure.

| | |
|---|---|
| **Project** | `beszel` |
| **Start it** | `./homelab up beszel` |
| **Settings** | `compose/beszel/.env`, created by `./homelab bootstrap` |
| **Apps** | Beszel hub, Beszel agent |

Addresses below use `127.0.0.1`, which means this machine only. To reach an app from other devices, set `HOST_BIND_IP` in `compose/beszel/.env` to the server's LAN IP and start the project again.

Every app below also has its own page, in a folder next to this file (those folders hold documentation only).

## Beszel hub
*Dashboard and database* · container `beszel` · [own page](beszel-hub/info.md)

<!-- app -->
Beszel is a lightweight server monitoring platform with history, Docker container statistics and alerts. The hub is the web dashboard and database that collects what its agents report.

- **In this kit:** `./homelab bootstrap` generates the administrator password (`BESZEL_USER_PASSWORD` in `compose/beszel/.env`) and the SSH keys that let the hub talk to the agent. After the first start run `./homelab beszel-register` (the setup wizard does it for you) to add the bundled agent. Sign-up is closed.
- **Open it:** <http://127.0.0.1:8090>
- **Your data:** `appdata/beszel/hub/` holds the database and the hub's private key.
- **Learn more:** [beszel.dev](https://beszel.dev)
<!-- /app -->

## Beszel agent
*Statistics collector* · container `beszel-agent` · [own page](beszel-agent/info.md)

<!-- app -->
The agent runs on the machine being monitored and reports CPU, memory, disk and per-container statistics to the hub.

- **In this kit:** It has no published port and sits on a private network shared only with the hub and the proxy; the hub connects to it over SSH. The `data/` disk is reported through an empty `data/.beszel` folder, so the agent never sees your files. Its network graph shows the container's interface, not the host's.
- **Your data:** `appdata/beszel/agent/` holds its small state file; `appdata/beszel/agent-key/` holds the hub's public key.
- **Learn more:** [beszel.dev](https://beszel.dev)
<!-- /app -->

## Supporting services

- **Docker socket proxy** (container `beszel-socket-proxy`, [own page](docker-socket-proxy/info.md)): The only container that holds the Docker socket. It allows only read-only requests for containers, images and info, on a private network shared only with the agent and the hub. [github.com/Tecnativa/docker-socket-proxy](https://github.com/Tecnativa/docker-socket-proxy)

## Good to know

- Do not create a `config.yml` in `appdata/beszel/hub/` unless you want that file to be the source of truth: the hub deletes systems that are not listed in it.
- Uptime Kuma cannot reach Beszel by design; Beszel can alert you when its agent stops reporting.

## More

- [README](../../README.md): how to install and run the whole kit.
- [docs/LOGS-AND-HOST-STATS.md](../../docs/LOGS-AND-HOST-STATS.md)
- [docs/ARCHITECTURE.md](../../docs/ARCHITECTURE.md)
