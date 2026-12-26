# Copyparty

> File server. Part of the **File server: Copyparty** project.

| | |
|---|---|
| **App** | Copyparty |
| **Container** | `copyparty` |
| **Project** | [`file-server`](../info.md): Copyparty |
| **Start it** | `./homelab up file-server` (starts the whole project) |
| **Settings** | `compose/file-server/.env`, created by `./homelab bootstrap` |

Addresses below use `127.0.0.1`, which means this machine only. To reach an app from other devices, set `HOST_BIND_IP` in `compose/file-server/.env` to the server's LAN IP and start the project again.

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

- [Project overview](../info.md): every app in this project.
- [README](../../../README.md): how to install and run the whole kit.
- [docs/SECURITY.md](../../../docs/SECURITY.md)
