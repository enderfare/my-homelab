# Books: Kavita

> Read manga, comics and ebooks in your browser.

| | |
|---|---|
| **Project** | `books` |
| **Start it** | `./homelab up books` |
| **Settings** | `compose/books/.env`, created by `./homelab bootstrap` |
| **Apps** | Kavita |

Addresses below use `127.0.0.1`, which means this machine only. To reach an app from other devices, set `HOST_BIND_IP` in `compose/books/.env` to the server's LAN IP and start the project again.

Every app below also has its own page, in a folder next to this file (those folders hold documentation only).

## Kavita
*Reading server* · container `kavita` · [own page](kavita/info.md)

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

- [README](../../README.md): how to install and run the whole kit.
