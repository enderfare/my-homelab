# Immich: photo and video backup

> Back up the photos and videos on your phone to your own server, and browse, search and share them.

| | |
|---|---|
| **Project** | `immich` |
| **Start it** | `./homelab install-immich`, then `./homelab up immich` |
| **Settings** | `compose/immich/.env`, created by `./homelab install-immich` |
| **Apps** | Immich |

Addresses below use `127.0.0.1`, which means this machine only. To reach an app from other devices, set `IMMICH_BIND_IP` in `compose/immich/.env` to the server's LAN IP and start the project again.

Every app below also has its own page, in a folder next to this file (those folders hold documentation only).

## Immich
*Photo and video library* · [own page](immich/info.md)

<!-- app -->
Immich is a high-performance, self-hosted photo and video backup solution, a replacement for Google Photos. Phone apps upload automatically, and the web and mobile apps offer albums, search, face recognition, maps and sharing.

- **In this kit:** Immich's own Compose bundle changes often, so this kit does not freeze a copy: `./homelab install-immich` downloads the current official files, stores uploads in `data/photos/`, keeps the database in `appdata/immich-postgres/` and binds the web port to localhost. The bundle runs the Immich server, a machine-learning service, PostgreSQL and a Redis-compatible store.
- **Open it:** Web interface and API: <http://127.0.0.1:2283> (the port 2283 is restricted to localhost unless you set `IMMICH_BIND_IP`).
- **Your data:** `data/photos/` holds your uploads. The database is backed up as a SQL dump (`pg_dumpall`) rather than by copying its files, so `./homelab backup` includes it.
- **Learn more:** [immich.app](https://immich.app)
<!-- /app -->

## Good to know

- Updating Immich follows its own upgrade notes, not `./homelab update` (which skips it on purpose).

## More

- [README](../../README.md): how to install and run the whole kit.
- [compose/immich/README.md](README.md)
- [docs/BACKUPS.md](../../docs/BACKUPS.md)
