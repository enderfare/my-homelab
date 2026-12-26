# n8n

> Workflow automation. Part of the **Automation: n8n and ntfy** project.

| | |
|---|---|
| **App** | n8n |
| **Container** | `n8n` |
| **Project** | [`automation`](../info.md): n8n, ntfy |
| **Start it** | `./homelab up automation` (starts the whole project) |
| **Settings** | `compose/automation/.env`, created by `./homelab bootstrap` |

Addresses below use `127.0.0.1`, which means this machine only. To reach an app from other devices, set `HOST_BIND_IP` in `compose/automation/.env` to the server's LAN IP and start the project again.

<!-- app -->
n8n is a workflow automation tool. Build flows visually that react to events and connect hundreds of apps and services, like a self-hosted Zapier.

- **In this kit:** Telemetry is switched off. `./homelab bootstrap` generates the key that encrypts the credentials stored in your workflows (`N8N_ENCRYPTION_KEY` in `compose/automation/.env`): keep it, because without it saved credentials cannot be read.
- **Open it:** <http://127.0.0.1:5678>
- **Your data:** `appdata/n8n/` holds workflows, credentials and execution history.
- **Learn more:** [n8n.io](https://n8n.io)
<!-- /app -->

## Other apps in this project

- [ntfy](../ntfy/info.md): Push notifications

## Good to know

- The notification topic in `compose/automation/.env` ships with a placeholder name; change it.

## More

- [Project overview](../info.md): every app in this project.
- [README](../../../README.md): how to install and run the whole kit.
- [docs/BACKUPS.md](../../../docs/BACKUPS.md)
