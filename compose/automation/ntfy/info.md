# ntfy

> Push notifications. Part of the **Automation: n8n and ntfy** project.

| | |
|---|---|
| **App** | ntfy |
| **Container** | `ntfy` |
| **Project** | [`automation`](../info.md): n8n, ntfy |
| **Start it** | `./homelab up automation` (starts the whole project) |
| **Settings** | `compose/automation/.env`, created by `./homelab bootstrap` |

Addresses below use `127.0.0.1`, which means this machine only. To reach an app from other devices, set `HOST_BIND_IP` in `compose/automation/.env` to the server's LAN IP and start the project again.

<!-- app -->
ntfy is a simple notification service: send a message with one HTTP request and receive it as a push notification on your phone or desktop.

- **In this kit:** The backup and update scripts can notify a topic (`NTFY_URL`, `NTFY_TOPIC`), and Uptime Kuma can use it for alerts. Choose a hard-to-guess topic name: anyone who knows a topic can read it.
- **Open it:** <http://127.0.0.1:8088>
- **Your data:** `appdata/ntfy/` holds the message cache and settings.
- **Learn more:** [ntfy.sh](https://ntfy.sh)
<!-- /app -->

## Other apps in this project

- [n8n](../n8n/info.md): Workflow automation

## Good to know

- The notification topic in `compose/automation/.env` ships with a placeholder name; change it.

## More

- [Project overview](../info.md): every app in this project.
- [README](../../../README.md): how to install and run the whole kit.
- [docs/BACKUPS.md](../../../docs/BACKUPS.md)
