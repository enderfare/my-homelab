# Remote access

## Preferred: Tailscale

Install Tailscale on the Linux host and on your trusted phones/computers. Use the host's Tailscale IP or MagicDNS name to reach services. Keep Compose bind addresses on localhost and expose only selected applications through a host-side Tailscale Serve/proxy arrangement after testing. Do not make management panels public.

## Optional: Caddy and public HTTPS

If family/friends need access without joining your tailnet, expose only selected services (typically Jellyfin or a configured file-share endpoint) through a reverse proxy with a real domain and HTTPS. Configure upstream application external URLs and trusted proxy headers correctly. Do not expose Vaultwarden, Dockge, Prometheus, Grafana or Shoko administration by default.

## LAN access

For Jellyfin TV clients, set `JELLYFIN_BIND_IP` to the server's specific LAN address in `compose/media/.env`. Check host firewall rules and router port forwarding. Do not assume Docker-published ports are private merely because no router rule was created.
