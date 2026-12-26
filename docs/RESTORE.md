# Restore procedure

1. Stop the affected application project before replacing live files.
2. Run `./homelab restore SNAPSHOT_ID` and extract to the default `restore-staging/` directory or another empty target.
3. Inspect the extracted paths, ownership, `.env` files and application-specific database dumps.
4. Restore only the required application data. Never copy a live PostgreSQL or Elasticsearch data directory over a running instance.
5. For Immich, restore the PostgreSQL dump using the supported Immich/PostgreSQL recovery procedure and restore the upload directory with matching permissions.
6. For Vaultwarden, restore its persistent `/data` contents while the container is stopped; verify file ownership and access.
7. For Tube Archivist, use a tested Elasticsearch snapshot restore procedure; reindex if required by upstream guidance.
8. Start the project, check logs and verify application state before allowing normal access.
9. Keep the pre-restore data until the recovered instance is verified.

A successful `restic restore` only extracts files. It does not automatically perform database migrations or application-specific restoration.
