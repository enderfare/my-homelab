# File server: Copyparty

> Browse, upload and download your own files from any browser.

| | |
|---|---|
| **Project** | `file-server` |
| **Start it** | `./homelab up file-server` |
| **Settings** | `compose/file-server/.env`, created by `./homelab bootstrap` |
| **Apps** | Copyparty |

Addresses below use `127.0.0.1`, which means this machine only. To reach an app from other devices, set `HOST_BIND_IP` in `compose/file-server/.env` to the server's LAN IP and start the project again.

Every app below also has its own page, in a folder next to this file (those folders hold documentation only).

## Copyparty
*File server* · container `copyparty` · [own page](copyparty/info.md)

<!-- app -->
Copyparty is a portable file server. Browse, upload and download files from any web browser, with resumable uploads, thumbnails and a built-in media player. It can also speak WebDAV, FTP and other protocols.

- **In this kit:** It serves `data/shared/`. Only the `admin` account has access. `./homelab bootstrap` generates its password (saved in `secrets/copyparty-admin-password`) and writes the settings to `appdata/copyparty/config/copyparty.conf`.
- **Open it:** <http://127.0.0.1:3923>
- **Your data:** Your files are in `data/shared/`; settings are in `appdata/copyparty/config/`.
- **Learn more:** [github.com/9001/copyparty](https://github.com/9001/copyparty)
<!-- /app -->

## Good to know

- To let other people in, add accounts and permissions in `appdata/copyparty/config/copyparty.conf`.

## More

- [README](../../README.md): how to install and run the whole kit.
- [docs/SECURITY.md](../../docs/SECURITY.md)
