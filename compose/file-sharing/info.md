# File sharing: Pingvin Share X

> Send large files to other people with a link, from your own server.

| | |
|---|---|
| **Project** | `file-sharing` |
| **Start it** | `./homelab up file-sharing` |
| **Settings** | `compose/file-sharing/.env`, created by `./homelab bootstrap` |
| **Apps** | Pingvin Share X |

Addresses below use `127.0.0.1`, which means this machine only. To reach an app from other devices, set `HOST_BIND_IP` in `compose/file-sharing/.env` to the server's LAN IP and start the project again.

Every app below also has its own page, in a folder next to this file (those folders hold documentation only).

## Pingvin Share X
*File sharing* · container `pingvin-share-x` · [own page](pingvin-share-x/info.md)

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

- [README](../../README.md): how to install and run the whole kit.
- [docs/REMOTE-ACCESS.md](../../docs/REMOTE-ACCESS.md)
- [docs/SECURITY.md](../../docs/SECURITY.md)
