# Tdarr: re-encode and check your library

> Automatically health-check your media and re-encode it to a smaller or more compatible format.

| | |
|---|---|
| **Project** | `tdarr` |
| **Start it** | `./homelab up tdarr` |
| **Settings** | `compose/tdarr/.env`, created by `./homelab bootstrap` |
| **Apps** | Tdarr |

Addresses below use `127.0.0.1`, which means this machine only. To reach an app from other devices, set `HOST_BIND_IP` in `compose/tdarr/.env` to the server's LAN IP and start the project again.

Every app below also has its own page, in a folder next to this file (those folders hold documentation only).

## Tdarr
*Transcoding automation* · container `tdarr` · [own page](tdarr/info.md)

<!-- app -->
Tdarr scans your media library and applies rules and plugins to it: check files for corruption, convert video to a more efficient codec such as H.265, strip unwanted streams, and more. It runs the work in parallel on one or many machines.

- **In this kit:** It follows a staging workflow: your library at `data/media/` is mounted read-only and results are written to `data/tdarr-staging/`, so nothing is replaced until you review it. An NVIDIA GPU is used when available (`HOMELAB_GPU`). The built-in worker node runs inside the same container.
- **Open it:**
  - Web interface: <http://127.0.0.1:8265>
  - Server port for extra worker nodes (not a web page): `127.0.0.1:8266`
- **Your data:** `appdata/tdarr/` holds the server database, configuration and logs; `appdata/tdarr/transcode/` is scratch space and is not backed up.
- **Learn more:** [tdarr.io](https://tdarr.io)
<!-- /app -->

## Good to know

- Start with one worker and a few test files; transcoding is demanding and quality settings matter.

## More

- [README](../../README.md): how to install and run the whole kit.
- [docs/MEDIA-WORKFLOWS.md](../../docs/MEDIA-WORKFLOWS.md)
- [docs/NVIDIA.md](../../docs/NVIDIA.md)
