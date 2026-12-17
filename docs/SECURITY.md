# Security hardening checklist

- Keep admin and database ports on `127.0.0.1` by default. To expose Jellyfin to LAN, set `JELLYFIN_BIND_IP` to a specific LAN interface address rather than `0.0.0.0` where possible.
- Do not port-forward Dockge, Docker API/socket, Prometheus, Grafana, Uptime Kuma, Shoko, Redis, Elasticsearch, or database ports.
- Use Tailscale for private remote administration. Public HTTPS should be limited to selected user-facing services with current authentication and secure proxy configuration.
- Protect `.env` files with mode `0600`; keep `secrets/`, `.restic-env`, appdata, database dumps and backup credentials out of Git.
- Vaultwarden has signups disabled by default. If creating the first account requires a temporary signup window, use private access, create the account, then set `SIGNUPS_ALLOWED=false` and recreate the container. Use HTTPS for clients. Keep the admin endpoint disabled unless needed; if enabled, use a hashed Argon2 admin token according to Vaultwarden documentation.
- Dockge mounts `/var/run/docker.sock`; anyone with Dockge admin access effectively controls the host. Restrict its access.
- Most projects can reach the shared `observability` network. Dockge is deliberately not attached to it and Prometheus's reload/quit API is disabled; keep it that way when adding services.
- qBittorrent shares Gluetun's network namespace. The Gluetun health dependency and firewall provide a kill-switch design, but verify your provider credentials, firewall behavior and external IP before relying on it.
- Copyparty bootstrap generates a random password and stores it in `secrets/copyparty-admin-password`; keep this file private and rotate the credential if exposed.
- cAdvisor is privileged and Node Exporter sees host filesystem/proc/sys metrics. Restrict monitoring network access.
- Pingvin Share X and Copyparty are file-sharing surfaces. Configure users, upload limits, expiration and reverse-proxy trust before remote sharing.
- Use strong unique credentials and MFA where supported. Do not reuse the Vaultwarden admin password elsewhere.
- Update images deliberately and back up application data before upgrades.
