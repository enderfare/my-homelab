# Uptime Kuma

> Uptime monitor. Part of the **Monitoring: Prometheus, Grafana, Uptime Kuma and exporters** project.

| | |
|---|---|
| **App** | Uptime Kuma |
| **Container** | `uptime-kuma` |
| **Project** | [`monitoring`](../info.md): Prometheus, Grafana, Uptime Kuma, Node Exporter, cAdvisor, NVIDIA DCGM Exporter |
| **Start it** | `./homelab up monitoring` (starts the whole project) |
| **Settings** | `compose/monitoring/.env`, created by `./homelab bootstrap` |

Addresses below use `127.0.0.1`, which means this machine only. To reach an app from other devices, set `HOST_BIND_IP` in `compose/monitoring/.env` to the server's LAN IP and start the project again.

<!-- app -->
Uptime Kuma checks that your services answer and alerts you, for example through ntfy, when one stops. It also offers simple status pages.

- **In this kit:** It sits on the shared `observability` network, so it can check other projects by container name. Monitors are created in its web interface; `docs/MUSIC-TRACKING-ANIME.md` lists addresses for several apps.
- **Open it:** <http://127.0.0.1:3002>
- **Your data:** `appdata/uptime-kuma/` holds the monitors and history. The first visit creates your account.
- **Learn more:** [github.com/louislam/uptime-kuma](https://github.com/louislam/uptime-kuma)
<!-- /app -->

## Other apps in this project

- [Prometheus](../prometheus/info.md): Metrics database
- [Grafana](../grafana/info.md): Dashboards
- [Node Exporter](../node-exporter/info.md): Host metrics
- [cAdvisor](../cadvisor/info.md): Container metrics
- [NVIDIA DCGM Exporter](../dcgm-exporter/info.md): GPU metrics (optional)

## Good to know

- Dozzle and Beszel (`dozzle`, `beszel`) are alternatives for logs and quick host statistics; they are kept off the shared network on purpose.

## More

- [Project overview](../info.md): every app in this project.
- [README](../../../README.md): how to install and run the whole kit.
- [docs/ARCHITECTURE.md](../../../docs/ARCHITECTURE.md)
- [docs/MUSIC-TRACKING-ANIME.md](../../../docs/MUSIC-TRACKING-ANIME.md)
