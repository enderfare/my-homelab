# Changelog

## 2.6.0 — a page for every app

### Added
- `compose/<project>/<app>/info.md` for every app and supporting container (45 pages, for example `compose/media/jellyfin/info.md`). Each page stands on its own: what the app is, why it is in the kit, where to open it, where its data lives, a link to the upstream project, how to start it, and links to the other apps in the same project. The whole project files (`compose/<project>/info.md`) are kept and now link to each app's page.
- `tests/test_app_info_files.py`: every container has exactly one page, the app folders hold documentation only, a page's text is identical to its section of the whole project file (so the two cannot drift), every page links to its project and siblings, relative links resolve, and the addresses and ports on a page are that app's own (including the ports of a container whose network it shares, such as qBittorrent behind Gluetun).

### Changed
- The shared text no longer says "above" or "below", so a page reads correctly on its own.

## 2.5.0 — an info.md for every project

### Added
- `compose/<project>/info.md` for all 21 projects: a plain-language explanation of what each app is, why it is in the kit, where to open it, where its data lives and where to learn more, plus the supporting containers (databases, proxies) and a short "good to know" list. The files were written against the Compose files, and `tests/test_info_files.py` fails if a container, a published port or a bind-address variable is missing from its file, if an address in it is not a published port, or if a link inside the repository is broken. The README project table links to every file.

### Fixed (documentation)
- Silo is labelled pre-release by its authors, and Maloja is in maintenance mode (security updates only); both are now stated in the docs, the setup wizard and the info files.
- Multi-Scrobbler's documentation link points at its current site.

## 2.4.0 — Silo, Dozzle and Beszel

### Added
- `silo` project: the **Silo** media server (films, series, audiobooks, ebooks, podcasts, manga; Jellyfin- and Audiobookshelf-compatible apps) using its official all-in-one image with the database inside. Libraries are mounted read-only, there is no `NET_ADMIN`, ports bind to localhost (web 8092, Jellyfin-compatible 8097, Audiobookshelf-compatible 13378), and an optional NVIDIA overlay is selected like the others. Bootstrap generates `SILO_SECRET_KEY`, which encrypts stored credentials: keep a copy.
- `dozzle` project: **Dozzle** live log viewer.
- `beszel` project: **Beszel** host and container statistics with alerts. Bootstrap generates the administrator password and the hub/agent SSH keys; `./homelab beszel-register` (run by the wizard) adds the bundled agent. It deliberately does not ship a `config.yml`, because the hub deletes systems that are not listed in that file.
- Dozzle and Beszel are siloed: a `:ro` socket mount does not restrict the Docker API, so each project gets its own `docker-socket-proxy` that allows only GET requests, on an `internal` network (no internet, no published ports) shared only with its tool, and neither tool joins the shared `observability` network. A test pins exactly which services may reach the Docker socket.
- `./homelab backup` now gives each container its own configured stop timeout (never less than 30 s), because Silo runs a database inside its container and asks for two minutes. Silo's scratch folders are not backed up.
- Tests for the siloing rules, Silo's settings, the Beszel registration helper (against a fake hub), key seeding and the backup change; Beszel's seeded user, key and agent connection were also checked against the real 0.21.2 hub and agent.

### Notes
- New host ports: Silo 8092, 8097 and 13378, Dozzle 8084, Beszel 8090 (none collide with existing ones).
- Uptime Kuma cannot reach Dozzle or Beszel, by design.

## 2.3.0 — music, tracking and anime

### Added
- `music` project: **Maloja** (scrobble database) and **Multi-Scrobbler** (feeds it from Jellyfin, Spotify and more). Bootstrap generates the Maloja admin password and an API key and seeds the key into Maloja's key store, so scrobbling works on first start; Jellyfin and other sources are enabled by setting variables in `compose/music/.env`.
- `yamtrack` project: **Yamtrack** (anime, manga, movie, TV, game and book tracker) with Redis. Jellyfin can post webhooks to it over the shared `media` network.
- `seanime` project: **Seanime** anime server. The project publishes no Docker image, so the kit uses the community image `ethxn/seanime` (source reviewed; pin it with `./homelab lock seanime`). The anime library and downloads are mounted read-only by default (`SEANIME_LIBRARY_MODE`), it reaches qBittorrent at `gluetun:8080`, and it has an optional NVIDIA overlay.
- Wizard presets "Anime & tracking" and "Music scrobbling"; "Full homelab" is now preset 9 and "Custom selection" preset 10.
- Homepage tiles, `docs/MUSIC-TRACKING-ANIME.md` (setup, integrations, Uptime Kuma monitor addresses), and a `./homelab doctor` check for a Maloja key store that lacks the Multi-Scrobbler key.
- Tests for the new wiring, and bootstrap tests for the new directories and key seeding.

Uptime Kuma was already part of the `monitoring` project, so it was not added a second time.

### Notes
- New host ports: Seanime 43211, Yamtrack 8002, Maloja 42010, Multi-Scrobbler 9078 (none collide with existing ones).
- Seanime's built-in torrent streaming does not use the VPN; torrents added through qBittorrent do.

## 2.2.0 — correctness, portability and tests

### Fixed
- **Port collisions.** In the "Full homelab" preset four pairs of services published the same default host port (Pingvin/VoceChat 3000, Homepage/Amphitheatre 3001, Uptime Kuma/Amphitheatre console 3002, Tube Archivist/Homebrewery 8000), so `./homelab up all` failed part-way. VoceChat now defaults to 3004, Amphitheatre to 3005 (console 3006) and Homebrewery to 8001, all overridable in `.env`.
- **Amphitheatre voice, camera and screen sharing.** The app treats LiveKit as unconfigured without `LIVEKIT_URL`, which the template never set; LiveKit also advertised its private container address to LAN clients. `LIVEKIT_URL` and `--node-ip` now follow `AMPHITHEATRE_BIND_IP` (override with `AMPHITHEATRE_NODE_IP`/`LIVEKIT_URL`). `OME_API_URL` is empty because OvenMediaEngine is not part of this kit. Secrets use `:?` guards.
- **Dockge.** The repository was mounted at `/opt/homelab`, but the Docker daemon resolves bind mounts on the host, so stacks deployed from the Dockge UI bound (and created) non-existent host paths. The repository is now mounted at its real host path (`HOMELAB_ROOT`, written by bootstrap). Dockge is also no longer attached to the shared `observability` network.
- **Backups.** Services stay down only while files are copied; they are restarted before `restic forget --prune` and `restic check`. Failure notices are sent after the restart so a local ntfy container can deliver them. Transcode and image caches are excluded, old Elasticsearch snapshots are pruned (`KEEP_ES_SNAPSHOTS`), every container ID is recorded before it is stopped, and a container that cannot be restarted is reported in the notice instead of being ignored.
- **`./homelab lock`** ignored image tags set in a project's `.env` and locked the template default instead; it now locks what you configured.
- **`./homelab update`** with no argument started projects you had never deployed; it now updates only deployed projects and waits for health checks so an unhealthy deployment triggers the rollback.
- **`./homelab doctor`** always warned about the Copyparty password (it inspected the tracked template instead of the generated config).
- The setup wizard printed a literal `\n`, and one failed project aborted the "start now" loop; failures are now collected and reported.
- `install-immich.sh` fails closed (and removes the download) if upstream's compose file no longer has the port line it restricts to loopback. `install-homebrewery.sh` no longer deletes a tracked file and fetches only the pinned commit.
- The CI ShellCheck step could not pass: `shellcheck` exits non-zero on seven of the original scripts (checked with 0.9.0, the version Ubuntu 24.04 ships). All scripts are now clean under `shellcheck -x`, and CI runs it that way.

### Added
- **Optional NVIDIA support.** The GPU reservation moved into `compose.nvidia.yaml` overlays for `media` and `tdarr`, selected by `HOMELAB_GPU=auto|nvidia|none`, so the kit starts on hosts without an NVIDIA GPU.
- `./homelab up` refuses to start a project whose `.env` still contains `CHANGE_ME_*`, `REPLACE_WITH_*` or `AUTO` placeholders (override: `HOMELAB_ALLOW_PLACEHOLDERS=true`); `up all` keeps going and reports failures at the end.
- Timezone defaults to the host timezone (bootstrap and the Immich installer) instead of a hard-coded one.
- Wizard asks for the LAN IP used by VoceChat and Amphitheatre; Homepage template lists every service in the kit.
- `scripts/projects.sh` is the single project list shared by `stack`, the wizard and backups.
- Tests: static consistency checks (project registry, port collisions, PORTS.md coverage, env templates, bootstrap placeholders) and behaviour tests for backup, stack, lock, update, doctor and bootstrap that run against stubbed `docker`, `restic` and `curl`.
- Dependabot for GitHub Actions.

### Upgrading from 2.1.0
- Existing `.env` files keep their explicit values: `VOCECHAT_PORT=3000` and `HOMEBREWERY_PORT=8000` stay as they are (edit them to adopt the new defaults), and your `TZ` is untouched.
- Amphitheatre's web UI and console move to host ports 3005 and 3006 unless you add `AMPHITHEATRE_PORT=3001` and `AMPHITHEATRE_ADMIN_PORT=3002` to its `.env`.
- Re-run `./homelab bootstrap` (it adds `HOMELAB_ROOT` to `compose/management/.env`), then `./homelab up management` to recreate Dockge with the corrected mount. Uptime Kuma checks that reached Dockge by container name stop working because it left the shared network; use the host address.
- Re-run `./homelab up monitoring` once so Prometheus restarts without the lifecycle API.
- NVIDIA hosts keep GPU acceleration for CLI deployments through `HOMELAB_GPU=auto`. Deployments started from the Dockge UI no longer include the GPU; see `docs/NVIDIA.md`.

### Changed
- Prometheus no longer enables `--web.enable-lifecycle`; reload with `docker kill -s HUP prometheus`.
- README no longer claims tags are version-pinned until you lock them; docs describe the secure-context limit for LAN voice/video.

## 2.1.0 — communication and creative tools

- Add VoceChat for persistent lightweight group chat.
- Add Amphitheatre with LiveKit and Valkey for LAN-first temporary rooms, voice and screen sharing.
- Add Homebrewery with MongoDB and a pinned upstream source installer.
- Add movie-night and D&D presets to the setup wizard.
- Include chat and Homebrewery persistent data in application-aware backups.
- Remove Matrix/Element from the planned service catalog; it is not included in this release.

## 2.0.0

- Add a guided installer with presets, per-project selection and host preflight.
- Add unified CLI for configuration, diagnostics, deployment, image locking and updates.
- Add Restic backup/restore helpers, Immich PostgreSQL export and Tube Archivist Elasticsearch snapshots.
- Quiesce repository-managed Compose containers during appdata backup and restart them afterward.
- Harden local service bindings, Vaultwarden defaults, secret handling and qBittorrent VPN namespace isolation.
- Add Prometheus, Grafana, Uptime Kuma, cAdvisor, Node Exporter and optional NVIDIA DCGM metrics.
- Add Tdarr staging workflow, Dockge and Homepage.
- Add GitHub Actions validation, issue/PR templates, contribution guidance and a private-by-default GitHub publisher.
