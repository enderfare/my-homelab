# Security: Vaultwarden

> Your own password manager that works with the Bitwarden apps.

| | |
|---|---|
| **Project** | `security` |
| **Start it** | `./homelab up security` |
| **Settings** | `compose/security/.env`, created by `./homelab bootstrap` |
| **Apps** | Vaultwarden |

Addresses below use `127.0.0.1`, which means this machine only. To reach an app from other devices, set `HOST_BIND_IP` in `compose/security/.env` to the server's LAN IP and start the project again.

Every app below also has its own page, in a folder next to this file (those folders hold documentation only).

## Vaultwarden
*Password manager* · container `vaultwarden` · [own page](vaultwarden/info.md)

<!-- app -->
Vaultwarden is a lightweight, self-hosted server that is compatible with the Bitwarden apps and browser extensions. Passwords, notes and cards are stored encrypted on your server.

- **In this kit:** Sign-ups and invitations are off by default (`SIGNUPS_ALLOWED=false`): switch sign-ups on just long enough to create your account, then off again. The admin page stays disabled unless you set `ADMIN_TOKEN`. Bitwarden's apps and browsers require HTTPS, so reach it through a reverse proxy or Tailscale (`docs/REMOTE-ACCESS.md`).
- **Open it:** <http://127.0.0.1:8085>
- **Your data:** `appdata/vaultwarden/` holds your encrypted vault. It is part of the backup: make sure backups work (`docs/BACKUPS.md`).
- **Learn more:** [github.com/dani-garcia/vaultwarden](https://github.com/dani-garcia/vaultwarden)
<!-- /app -->

## Good to know

- This is the most sensitive project in the kit: keep it on localhost or behind HTTPS, and test a restore.

## More

- [README](../../README.md): how to install and run the whole kit.
- [docs/REMOTE-ACCESS.md](../../docs/REMOTE-ACCESS.md)
- [docs/BACKUPS.md](../../docs/BACKUPS.md)
- [docs/SECURITY.md](../../docs/SECURITY.md)
