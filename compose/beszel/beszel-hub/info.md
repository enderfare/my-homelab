# Beszel hub

> Dashboard and database. Part of the **Beszel: host and container statistics** project.

| | |
|---|---|
| **App** | Beszel hub |
| **Container** | `beszel` |
| **Project** | [`beszel`](../info.md): Beszel hub, Beszel agent |
| **Start it** | `./homelab up beszel` (starts the whole project) |
| **Settings** | `compose/beszel/.env`, created by `./homelab bootstrap` |

Addresses below use `127.0.0.1`, which means this machine only. To reach an app from other devices, set `HOST_BIND_IP` in `compose/beszel/.env` to the server's LAN IP and start the project again.

<!-- app -->
Beszel is a lightweight server monitoring platform with history, Docker container statistics and alerts. The hub is the web dashboard and database that collects what its agents report.

- **In this kit:** `./homelab bootstrap` generates the administrator password (`BESZEL_USER_PASSWORD` in `compose/beszel/.env`) and the SSH keys that let the hub talk to the agent. After the first start run `./homelab beszel-register` (the setup wizard does it for you) to add the bundled agent. Sign-up is closed.
- **Open it:** <http://127.0.0.1:8090>
- **Your data:** `appdata/beszel/hub/` holds the database and the hub's private key.
- **Learn more:** [beszel.dev](https://beszel.dev)
<!-- /app -->

## Other apps in this project

- [Beszel agent](../beszel-agent/info.md): Statistics collector
- [Docker socket proxy](../docker-socket-proxy/info.md): supporting service

## Good to know

- Do not create a `config.yml` in `appdata/beszel/hub/` unless you want that file to be the source of truth: the hub deletes systems that are not listed in it.
- Uptime Kuma cannot reach Beszel by design; Beszel can alert you when its agent stops reporting.

## More

- [Project overview](../info.md): every app in this project.
- [README](../../../README.md): how to install and run the whole kit.
- [docs/LOGS-AND-HOST-STATS.md](../../../docs/LOGS-AND-HOST-STATS.md)
- [docs/ARCHITECTURE.md](../../../docs/ARCHITECTURE.md)
