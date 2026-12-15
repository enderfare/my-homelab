# Changelog

## 2.0.0

- Add a guided installer with presets, per-project selection and host preflight.
- Add unified CLI for configuration, diagnostics, deployment, image locking and updates.
- Add Restic backup/restore helpers, Immich PostgreSQL export and Tube Archivist Elasticsearch snapshots.
- Quiesce repository-managed Compose containers during appdata backup and restart them afterward.
- Harden local service bindings, Vaultwarden defaults, secret handling and qBittorrent VPN namespace isolation.
- Add Prometheus, Grafana, Uptime Kuma, cAdvisor, Node Exporter and optional NVIDIA DCGM metrics.
- Add Tdarr staging workflow, Dockge and Homepage.
- Add GitHub Actions validation, issue/PR templates, contribution guidance and a private-by-default GitHub publisher.


## 2.1.0 — communication and creative tools

- Add VoceChat for persistent lightweight group chat.
- Add Amphitheatre with LiveKit and Valkey for LAN-first temporary rooms, voice and screen sharing.
- Add Homebrewery with MongoDB and a pinned upstream source installer.
- Add movie-night and D&D presets to the setup wizard.
- Include chat and Homebrewery persistent data in application-aware backups.
- Remove Matrix/Element from the planned service catalog; it is not included in this release.
