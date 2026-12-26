# Homelab Starter Kit v2

[![CI](https://github.com/OWNER/REPOSITORY/actions/workflows/ci.yml/badge.svg)](https://github.com/OWNER/REPOSITORY/actions/workflows/ci.yml)

A modular, Linux-first Docker Compose homelab repository for media, anime, books, photos, file sharing, private chat, movie-night rooms, D&D homebrew authoring, password management, monitoring, backups and automation. It includes a guided installer, a unified CLI, health/pre-flight checks, image digest locking, Restic backup/restore helpers and GitHub Actions validation.

> **Safety first:** this repository generates deployment templates; it does not make every application production-secure automatically. Review `.env` files, reverse-proxy settings, backups, resource use and application-specific documentation before exposing anything remotely.

## Included Compose projects

| Project | Main services | Purpose |
|---|---|---|
| [`media`](compose/media/info.md) | Jellyfin, Shoko, Seerr | Streaming, anime metadata and requests |
| [`downloads`](compose/downloads/info.md) | Sonarr, Radarr, Prowlarr, Bazarr, Gluetun, qBittorrent | Media automation; qBittorrent shares Gluetun's network namespace |
| [`seanime`](compose/seanime/info.md) | Seanime | Anime media server and AniList manager; unofficial community image, library mounted read-only |
| [`silo`](compose/silo/info.md) | Silo | Media server for films, series, audiobooks, ebooks, podcasts and manga with Jellyfin- and Audiobookshelf-compatible apps; library mounted read-only |
| [`music`](compose/music/info.md) | Maloja, Multi-Scrobbler | Self-hosted scrobble database and the scrobbler that feeds it from Jellyfin, Spotify and more |
| [`yamtrack`](compose/yamtrack/info.md) | Yamtrack, Redis | Tracker for anime, manga, movies, TV, games and books |
| [`youtube`](compose/youtube/info.md) | Tube Archivist, Redis, Elasticsearch | YouTube archive and search |
| [`books`](compose/books/info.md) | Kavita | Manga, comics and ebooks |
| [`immich`](compose/immich/info.md) | Official upstream Immich bundle | Photo and video library; installed separately |
| [`file-sharing`](compose/file-sharing/info.md) | Pingvin Share X | Temporary file-sharing links |
| [`file-server`](compose/file-server/info.md) | Copyparty | Web file server and file transfer |
| [`tdarr`](compose/tdarr/info.md) | Tdarr Server + internal Node | Media validation and transcoding to staging |
| [`security`](compose/security/info.md) | Vaultwarden | Bitwarden-compatible password manager |
| [`management`](compose/management/info.md) | Dockge, Homepage | Compose management and dashboard |
| [`monitoring`](compose/monitoring/info.md) | Uptime Kuma, Prometheus, Grafana, cAdvisor, Node Exporter, optional DCGM Exporter | Availability, host/container/GPU metrics |
| [`dozzle`](compose/dozzle/info.md) | Dozzle, Docker socket proxy | Live container logs; Docker API access only through a restricted proxy on a private network |
| [`beszel`](compose/beszel/info.md) | Beszel hub and agent, Docker socket proxy | Host and container statistics with alerts; agent and proxy have no published ports |
| [`automation`](compose/automation/info.md) | n8n, ntfy | Workflow automation and notifications |
| [`vocechat`](compose/vocechat/info.md) | VoceChat | Lightweight persistent group chat; free community edition supports up to 20 members |
| [`amphitheatre`](compose/amphitheatre/info.md) | Amphitheatre, LiveKit, Valkey | Temporary movie-night rooms with text, voice, camera and screen sharing; LAN-first template |
| [`homebrewery`](compose/homebrewery/info.md) | Homebrewery, MongoDB | Self-hosted D&D homebrew editor; source is fetched at a pinned upstream commit and built locally |

Each project folder has an `info.md` that explains, in plain language, what every app in it is. Every app (and every supporting container such as a database) also has its own page in a folder of its own, for example `compose/media/jellyfin/info.md`. Those app folders hold documentation only, and their text is identical to the matching section of the project file.

Shokofin is a **Jellyfin plugin**, not a separate container. VoceChat and Amphitheatre are separate chat options: VoceChat is persistent, while Amphitheatre is designed around temporary hangout rooms. Homebrewery is independent of the media and chat services. Optional additions such as Nextcloud, Paperless-ngx, Ollama and Home Assistant are catalogued in `docs/SERVICE-CATALOG.md` but are not installed by default.

## Quick start

1. Install Docker Engine and the Docker Compose v2 plugin on a supported Linux host. GPU acceleration is optional: with an NVIDIA GPU, install the host driver and NVIDIA Container Toolkit first (`docs/NVIDIA.md`); without one, Jellyfin and Tdarr simply run on the CPU.
2. Clone this repository and enter it:

   ```bash
   git clone https://github.com/OWNER/homelab-starter-kit.git
   cd homelab-starter-kit
   chmod +x homelab scripts/*.sh scripts/stack
   ```

3. Run the guided setup (includes Media, Movie Night, D&D, Anime & tracking and Music presets; Silo, Dozzle and Beszel are available under Custom selection):

   ```bash
   ./homelab install
   ```

4. Or perform the steps manually:

   ```bash
   ./homelab bootstrap
   ./homelab doctor
   ./homelab plan
   ./homelab validate
   ```

5. Review each generated `compose/*/.env`; set VPN provider credentials before starting the `downloads` project. Then lock image digests and start only what you selected:

   ```bash
   ./homelab lock media
   ./homelab up media
   ```

For Homebrewery, the wizard fetches its pinned upstream source before deployment; `./homelab install-homebrewery` can also be run manually. The default host binding is `127.0.0.1` for web admin interfaces. Jellyfin is also localhost-only by default; change `JELLYFIN_BIND_IP` to your chosen LAN IP if LAN devices need direct access. Do not router-forward administration ports.

## CLI reference

```text
./homelab install                 # interactive presets and service selection
./homelab bootstrap               # directories, .env files, generated secrets, shared networks
./homelab doctor                  # host, GPU, sysctl, storage and Compose diagnostics
./homelab plan                    # show project/service/image inventory
./homelab validate                # Docker Compose config validation
./homelab up media                # start one project
./homelab status all              # show project status
./homelab logs youtube            # follow project logs
./homelab lock media              # resolve tags to immutable image digests
./homelab update media            # save previous locks, refresh digests, redeploy
./homelab backup                  # Restic backup, after configuring docs/BACKUPS.md
./homelab restore [snapshot-id]   # extract to a staging directory; never auto-overwrites live data
./homelab install-immich          # fetch current official Immich Compose bundle
./homelab configure               # rerun the guided configuration wizard
./homelab publish                 # create/push a private GitHub repo with gh CLI
```

Run `./homelab help` for the full list. `down` stops containers but does not delete bind-mounted app data. Shared external Docker networks are created by bootstrap and are intentionally not removed by individual stack shutdowns.

## Image reproducibility and updates

Compose templates start from image tags, several of them floating (`:latest`). `./homelab lock PROJECT` pulls the current references and writes immutable `repo@sha256:...` digests into ignored files under `locks/`; the stack wrapper reads those lock files on subsequent deploys, so lock before your first real deployment (the setup wizard offers it). A tag you set yourself in a project's `.env` (for example `IMAGE_AMPHITHEATRE=...`) is the one that gets locked. Deployments started from the Dockge UI do not read lock files. Commit lock files only if you deliberately want to share a precise image set in a private repository; they are ignored by default.

`./homelab update [PROJECT]` requires a configured Restic backup unless you explicitly set `HOMELAB_SKIP_BACKUP=true`. Without a project name it updates only projects that are already deployed; it never starts ones you did not. It saves the previous digest lock under `rollback/`, resolves configured image tags to new digests, and redeploys, waiting for health checks. If a deployment fails or never becomes healthy it attempts to restore the previous image lock. **This is image rollback, not a database/schema rollback.** Immich is excluded from digest-managed updates because its official upstream bundle is installed separately; follow Immich's own upgrade procedure.

## Troubleshooting

- **"Refusing to start ...: unfilled placeholder values"** — run `./homelab bootstrap` (it generates secrets) and fill in anything it cannot know, such as VPN credentials for `downloads`.
- **"port is already allocated"** — another program on the host uses that port. Change the project's `*_PORT` variable in its `.env`; the defaults of this kit never collide with each other (`docs/PORTS.md`).
- **"could not select device driver nvidia"** — the NVIDIA overlay is on but Docker has no NVIDIA runtime: set `HOMELAB_GPU=none`, or install the toolkit (`docs/NVIDIA.md`).
- **Dockge shows empty app data** — run `./homelab bootstrap` so `HOMELAB_ROOT` in `compose/management/.env` matches where this repository lives, then `./homelab up management`.
- **Anything else** — `./homelab doctor` checks the host, the generated files and the Compose templates.

## Backups

Set up Restic and a separate/offsite repository as described in `docs/BACKUPS.md`, then run `./homelab backup`. When present, the helper exports Immich PostgreSQL and creates a native Tube Archivist Elasticsearch snapshot. It briefly stops the kit's running Compose containers while copying appdata and restarts them as soon as the copy finishes, before pruning and verifying the repository. Large media/YouTube archives are opt-in using `BACKUP_INCLUDE_LARGE_MEDIA=true` in the Restic environment. Schedule backups during a quiet period.

The restore helper extracts into `restore-staging/`; it never blindly replaces live application directories. Follow `docs/RESTORE.md` for application-aware recovery.

## Security model

- Admin interfaces bind to loopback by default. For LAN access, bind to a specific trusted LAN interface or use Tailscale/private proxying.
- Tailscale on the host is the recommended private remote-access option. Public access through Caddy is optional and should be limited to services explicitly designed for it.
- Vaultwarden signups are disabled by default. Use HTTPS/private access and configure its admin token only if needed.
- Dockge mounts the Docker socket, which grants effective host-level control. Protect it like root access.
- qBittorrent shares Gluetun's network namespace and waits for Gluetun health. Configure valid VPN credentials before starting downloads.
- Tdarr reads the source media library read-only and writes output to `data/tdarr-staging`. Test before promoting files.
- cAdvisor is privileged and Node Exporter mounts host system paths read-only. Keep monitoring ports private.
- `.env`, secrets, appdata (including generated Copyparty/Homepage configuration), data, Restic credentials and lock files are excluded from Git. Tracked files under `config/` are templates only.

Read `docs/SECURITY.md` and `docs/REMOTE-ACCESS.md` before remote exposure. For local chat and movie-night setup, see `docs/MOVIE-NIGHT.md`.

## GitHub repository checks

GitHub Actions runs Bash syntax checks, ShellCheck, Python tests and Docker Compose configuration validation for every project and optional overlay. The tests cover the compose files, env templates, ports and docs, and exercise the scripts (backup ordering, update and rollback, image locking, bootstrap, doctor) against stubbed `docker`, `restic` and `curl`, so they need no Docker daemon: `python3 -m unittest discover -s tests` (requires PyYAML). Contributions should include updated docs and tests when changing scripts or Compose files. See `CONTRIBUTING.md`.

To publish this checkout to your own GitHub account, install the [GitHub CLI](https://cli.github.com/), run `gh auth login`, then run `./homelab publish`. The publisher defaults to a **private** repository named `homelab-starter-kit`. To choose another name or visibility, set `HOMELAB_REPO_NAME` and `HOMELAB_REPO_VISIBILITY=private|public`. It refuses to publish runtime/secret paths. Review the staged diff before accepting the commit.

## Documentation

- `docs/ARCHITECTURE.md` — project and network topology.
- `docs/CONFIGURATION.md` — storage paths, bind addresses, Homepage and environment settings.
- `docs/SERVICE-CATALOG.md` — included and optional services.
- `docs/SECURITY.md` — secrets, exposure and hardening.
- `docs/REMOTE-ACCESS.md` — Tailscale and HTTPS guidance.
- `docs/NVIDIA.md` — NVIDIA Container Toolkit and GPU usage.
- `docs/MEDIA-WORKFLOWS.md` — Shoko, Jellyfin, downloads and Tdarr workflow.
- `docs/MUSIC-TRACKING-ANIME.md` — Maloja, Multi-Scrobbler, Yamtrack and Seanime, plus Uptime Kuma monitors for them.
- `docs/SILO.md` — the Silo media server.
- `docs/LOGS-AND-HOST-STATS.md` — Dozzle and Beszel, and how Docker API access is siloed.
- `docs/BACKUPS.md` — Restic repository, database exports and retention.
- `docs/RESTORE.md` — cautious restore procedure.
- `docs/PORTS.md` — local port inventory.
- `docs/SOURCES.md` — upstream documentation references.

## Limitations

This bundle has not been run on your hardware. It cannot determine your exact GPU codec support, disk layout, public DNS/domain, VPN subscription/provider credentials or chosen backup destination. Immich is fetched from upstream at install time, so that component changes independently of this repository. Always review upstream release notes.
