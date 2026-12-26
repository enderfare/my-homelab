# Automation: n8n and ntfy

> Connect your services with automatic workflows, and get push notifications on your phone.

| | |
|---|---|
| **Project** | `automation` |
| **Start it** | `./homelab up automation` |
| **Settings** | `compose/automation/.env`, created by `./homelab bootstrap` |
| **Apps** | n8n, ntfy |

Addresses below use `127.0.0.1`, which means this machine only. To reach an app from other devices, set `HOST_BIND_IP` in `compose/automation/.env` to the server's LAN IP and start the project again.

Every app below also has its own page, in a folder next to this file (those folders hold documentation only).

## n8n
*Workflow automation* · container `n8n` · [own page](n8n/info.md)

<!-- app -->
n8n is a workflow automation tool. Build flows visually that react to events and connect hundreds of apps and services, like a self-hosted Zapier.

- **In this kit:** Telemetry is switched off. `./homelab bootstrap` generates the key that encrypts the credentials stored in your workflows (`N8N_ENCRYPTION_KEY` in `compose/automation/.env`): keep it, because without it saved credentials cannot be read.
- **Open it:** <http://127.0.0.1:5678>
- **Your data:** `appdata/n8n/` holds workflows, credentials and execution history.
- **Learn more:** [n8n.io](https://n8n.io)
<!-- /app -->

## ntfy
*Push notifications* · container `ntfy` · [own page](ntfy/info.md)

<!-- app -->
ntfy is a simple notification service: send a message with one HTTP request and receive it as a push notification on your phone or desktop.

- **In this kit:** The backup and update scripts can notify a topic (`NTFY_URL`, `NTFY_TOPIC`), and Uptime Kuma can use it for alerts. Choose a hard-to-guess topic name: anyone who knows a topic can read it.
- **Open it:** <http://127.0.0.1:8088>
- **Your data:** `appdata/ntfy/` holds the message cache and settings.
- **Learn more:** [ntfy.sh](https://ntfy.sh)
<!-- /app -->

## Good to know

- The notification topic in `compose/automation/.env` ships with a placeholder name; change it.

## More

- [README](../../README.md): how to install and run the whole kit.
- [docs/BACKUPS.md](../../docs/BACKUPS.md)
