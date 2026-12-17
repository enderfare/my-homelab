# Configuration guide

## Host and storage paths

The default layout is rooted at the repository directory. Keep `appdata/` on SSD storage where possible. Media and archive directories can be moved to a larger mounted disk by editing the bind-mount paths in the corresponding Compose files, or by mounting the disk at `data/` before running `./homelab bootstrap`. Do not move an application's database directory while its container is running.

## Bind addresses

Web interfaces bind to `127.0.0.1` by default. This is intentional. For LAN-only access, set `HOST_BIND_IP` in the relevant project's `.env` to the server's LAN address. For tailnet-only direct access, you can bind selected project ports to the server's Tailscale IP instead. Alternatively, keep localhost binds and configure a carefully scoped local reverse proxy or Tailscale Serve. Avoid `0.0.0.0` unless you understand the host firewall and network exposure.

Jellyfin uses the separate `JELLYFIN_BIND_IP` setting because it is commonly accessed by TVs and media clients. Set it to a specific LAN address when needed.

## Homepage

The setup wizard can replace `SERVER-IP` in the generated `appdata/homepage/config/services.yaml` with a LAN address or Tailscale MagicDNS name and set `HOMEPAGE_ALLOWED_HOSTS` in `compose/management/.env`. The Host header value should match how you open Homepage (including a port when one is present). The tracked files under `config/homepage/` remain unchanged templates.

## Timezone and ownership

Set `TZ` in project `.env` files to your IANA timezone. Bootstrap sets `PUID`/`PGID` from the invoking user or sudo user for LinuxServer and other compatible images. Some images use their own user model; check upstream documentation before changing ownership recursively.

## Secrets

Bootstrap generates high-entropy values for supported services and writes `.env` files with mode `0600`. Keep `secrets/`, `.env` files, and Restic credentials outside version control. Copy backup password material to a separate safe location; a backup repository without its password cannot be decrypted.


## Chat and creative applications

- **VoceChat** persists group conversations. Its free community edition is limited to 20 members. It binds to loopback by default; set `VOCECHAT_BIND_IP` to the server's LAN IP for local-network clients.
- **Amphitheatre** provides temporary rooms with text, voice, camera and screen sharing. The included profile is for LAN/local testing without a public reverse proxy. Set `AMPHITHEATRE_BIND_IP` to the server's LAN IP for other devices on the home network. LiveKit uses TCP 7880/7881 and UDP 7882; allow those ports only on the trusted LAN. The web UI is on host port 3005 (`AMPHITHEATRE_PORT`) and the operator console on 3006 (`AMPHITHEATRE_ADMIN_PORT`) stays bound to loopback. The LiveKit URL the browser uses and the media address LiveKit advertises both follow `AMPHITHEATRE_BIND_IP`; when you bind to `0.0.0.0`, set `AMPHITHEATRE_NODE_IP` to the LAN IP instead. See `docs/MOVIE-NIGHT.md` for the HTTPS requirement of microphone, camera and screen capture. For internet access, use the upstream HTTPS deployment guide rather than exposing this local profile.
- **Homebrewery** is built from a pinned upstream source revision using `./homelab install-homebrewery`. The source and generated `config/docker.json` live under ignored `sources/homebrewery/`; MongoDB data lives under `appdata/homebrewery/mongo/`. Set `host` in `sources/homebrewery/config/docker.json` to the hostname and port clients will use if you do not reach it as `localhost:8001` (the default `HOMEBREWERY_PORT`; `./homelab install-homebrewery` writes it from that variable). MongoDB 8 requires AVX-capable CPUs.
