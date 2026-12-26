# Kavita

> Reading server. Part of the **Books: Kavita** project.

| | |
|---|---|
| **App** | Kavita |
| **Container** | `kavita` |
| **Project** | [`books`](../info.md): Kavita |
| **Start it** | `./homelab up books` (starts the whole project) |
| **Settings** | `compose/books/.env`, created by `./homelab bootstrap` |

Addresses below use `127.0.0.1`, which means this machine only. To reach an app from other devices, set `HOST_BIND_IP` in `compose/books/.env` to the server's LAN IP and start the project again.

<!-- app -->
Kavita is a fast, self-hosted reading server for manga, comics and ebooks, with a web reader, reading progress, collections and user accounts.

- **In this kit:** It reads `data/books/manga`, `data/books/comics` and `data/books/ebooks`, all mounted read-only. Add them as libraries after the first start.
- **Open it:** <http://127.0.0.1:5000>
- **Your data:** `appdata/kavita/` holds the database, settings and cached covers.
- **Learn more:** [kavitareader.com](https://www.kavitareader.com)
<!-- /app -->

## Good to know

- The first visit creates the administrator account.

## More

- [Project overview](../info.md): every app in this project.
- [README](../../../README.md): how to install and run the whole kit.
