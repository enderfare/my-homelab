# Pingvin Share X

> File sharing. Part of the **File sharing: Pingvin Share X** project.

| | |
|---|---|
| **App** | Pingvin Share X |
| **Container** | `pingvin-share-x` |
| **Project** | [`file-sharing`](../info.md): Pingvin Share X |
| **Start it** | `./homelab up file-sharing` (starts the whole project) |
| **Settings** | `compose/file-sharing/.env`, created by `./homelab bootstrap` |

Addresses below use `127.0.0.1`, which means this machine only. To reach an app from other devices, set `HOST_BIND_IP` in `compose/file-sharing/.env` to the server's LAN IP and start the project again.

<!-- app -->
Pingvin Share X is a self-hosted file sharing platform, an alternative to WeTransfer. Upload files and send a link, optionally with an expiry date, a password or a visitor limit, or create a "reverse share" so someone else can upload files to you. It is the maintained fork of Pingvin Share, whose original repository was archived in 2025.

- **In this kit:** The image is pinned to `v2.2.1`. Sharing with people outside your home needs HTTPS and a deliberate decision to expose it (`docs/REMOTE-ACCESS.md`, `docs/SECURITY.md`).
- **Open it:** <http://127.0.0.1:3000>
- **Your data:** `appdata/pingvin-share-x/data/` holds the shares and settings; `appdata/pingvin-share-x/images/` holds uploaded images.
- **Learn more:** [github.com/smp46/pingvin-share-x](https://github.com/smp46/pingvin-share-x)
<!-- /app -->

## Good to know

- The first visit creates the administrator account.

## More

- [Project overview](../info.md): every app in this project.
- [README](../../../README.md): how to install and run the whole kit.
- [docs/REMOTE-ACCESS.md](../../../docs/REMOTE-ACCESS.md)
- [docs/SECURITY.md](../../../docs/SECURITY.md)
