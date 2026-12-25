# VoceChat: private group chat

> A small, fast chat server for you and your friends that stays on your own hardware.

| | |
|---|---|
| **Project** | `vocechat` |
| **Start it** | `./homelab up vocechat` |
| **Settings** | `compose/vocechat/.env`, created by `./homelab bootstrap` |
| **Apps** | VoceChat |

Addresses below use `127.0.0.1`, which means this machine only. To reach an app from other devices, set `VOCECHAT_BIND_IP` in `compose/vocechat/.env` to the server's LAN IP and start the project again.

## VoceChat
*Chat server* · container `vocechat-server`

VoceChat is a lightweight self-hosted chat server with channels, private messages, file sharing and apps for the web and phones. Everything stays on your server.

- **In this kit:** It is meant for a standing conversation that is still there between movie nights. The free community edition is limited to 20 members. Set `VOCECHAT_BIND_IP` to the server's LAN IP so friends on your network can reach it.
- **Open it:** <http://127.0.0.1:3004>
- **Your data:** `appdata/vocechat/data/` holds messages, files and settings.
- **Learn more:** [voce.chat](https://voce.chat)

## Good to know

- For one-off movie-night rooms with voice and screen sharing see Amphitheatre (`amphitheatre`).

## More

- [README](../../README.md): how to install and run the whole kit.
- [docs/MOVIE-NIGHT.md](../../docs/MOVIE-NIGHT.md)
