# Immich installation

Immich publishes a maintained Compose bundle and environment template. To avoid freezing an outdated copy in this starter ZIP, run the installer from the repository root:

```bash
./scripts/install-immich.sh
```

The script downloads the latest official `docker-compose.yml` and `example.env` from Immich's release assets, sets upload storage to `data/photos`, sets the PostgreSQL data directory to local `appdata/immich-postgres`, generates a database password, and saves the resulting files here. Review the generated `.env` and Compose file before starting.

Start and manage it with:

```bash
./scripts/stack config immich
./scripts/stack up immich
./scripts/stack logs immich
```

Do not move Immich's PostgreSQL data directory onto NFS/SMB. The upstream Compose file may change over time; review its release notes and upgrade instructions before updating.
