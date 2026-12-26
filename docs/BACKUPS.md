# Backups with Restic

A filesystem copy of a live database directory is not automatically a consistent backup. Configure Restic with a separate physical disk or remote repository.

## 1. Install Restic

Install Restic from your Linux distribution or its official release channel. Create a protected environment file:

```bash
sudo install -d -m 700 /etc/homelab-restic
sudo sh -c 'openssl rand -base64 48 > /etc/homelab-restic/password'
sudo chmod 600 /etc/homelab-restic/password
sudo tee /etc/homelab-restic/env >/dev/null <<'EOF'
RESTIC_REPOSITORY=/mnt/backup/restic-homelab
RESTIC_PASSWORD_FILE=/etc/homelab-restic/password
KEEP_DAILY=7
KEEP_WEEKLY=4
KEEP_MONTHLY=6
KEEP_ES_SNAPSHOTS=3
# Optional ntfy notification:
NTFY_URL=http://127.0.0.1:8088
NTFY_TOPIC=homelab-backup-change-this
NTFY_TOKEN=
# Set true only if your backup target has enough capacity:
BACKUP_INCLUDE_LARGE_MEDIA=false
EOF
sudo chmod 600 /etc/homelab-restic/env
```

Replace `/mnt/backup` with a separate mounted disk or an SFTP/S3 repository URL. Keep the password file somewhere safe and independent of the backup target. Initialize once:

```bash
sudo bash -c 'set -a; source /etc/homelab-restic/env; set +a; restic init'
```

## 2. Run backup

```bash
sudo RESTIC_ENV_FILE=/etc/homelab-restic/env /srv/homelab/homelab backup
```

The helper backs up Compose files, configuration, appdata, lock files, secrets, source scripts/docs, photos, books, shared files and the Elasticsearch snapshot repository. If Immich is running, it exports PostgreSQL with `pg_dumpall`. If Tube Archivist Elasticsearch is running, it registers the mounted `/snapshots` filesystem repository and creates an authenticated Elasticsearch snapshot. It then briefly stops the running containers of this kit's Compose projects (matched by Compose project name, so CLI and Dockge-created projects are both covered), so SQLite and other file-backed application data are quiescent during the Restic copy. The containers are restarted as soon as the copy finishes, before the repository is pruned and verified, so a long `restic forget --prune` or `restic check` does not extend the downtime. Each container is given its own configured stop timeout (never less than 30 seconds), because Silo runs a database inside its container and asks for two minutes. Rebuildable caches (`appdata/jellyfin/cache`, `appdata/tdarr/transcode`, `appdata/silo/transcode`, `appdata/silo/download-artifacts`) are not backed up. Raw Immich PostgreSQL and Elasticsearch data directories are excluded; their native dumps/snapshots are included instead.

The Elasticsearch snapshot step requires the host `curl` command and a reachable Docker bridge IP for `archivist-es`. The script fails rather than silently claiming a successful backup if the snapshot cannot be created. After a successful snapshot only the newest `KEEP_ES_SNAPSHOTS` (default 3) snapshots are kept, so `backups/elasticsearch` cannot grow without bound.

**Downtime:** the file copy briefly interrupts all running Compose projects managed from this repository. Schedule backups during a quiet period.

Large media and YouTube archives are omitted by default. Set `BACKUP_INCLUDE_LARGE_MEDIA=true` in the Restic environment if you intentionally want them included; budget storage accordingly.

## 3. Schedule

Example systemd timer files are under `systemd/`. Review their paths, run user, environment file and mount dependencies before installing them. A backup should not run until its destination is mounted and writable.

## 4. Restore

Run `./homelab restore [snapshot-id]`. Data is extracted under `restore-staging/` by default and is not copied into live paths automatically. Follow `docs/RESTORE.md` and each application's supported restore steps.

## 5. Retention and testing

The helper defaults to 7 daily, 4 weekly and 6 monthly snapshots; tune via environment variables. Run `restic check` periodically and perform a restore test. A backup that has never been restored is unproven.
