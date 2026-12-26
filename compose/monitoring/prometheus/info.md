# Prometheus

> Metrics database. Part of the **Monitoring: Prometheus, Grafana, Uptime Kuma and exporters** project.

| | |
|---|---|
| **App** | Prometheus |
| **Container** | `prometheus` |
| **Project** | [`monitoring`](../info.md): Prometheus, Grafana, Uptime Kuma, Node Exporter, cAdvisor, NVIDIA DCGM Exporter |
| **Start it** | `./homelab up monitoring` (starts the whole project) |
| **Settings** | `compose/monitoring/.env`, created by `./homelab bootstrap` |

Addresses below use `127.0.0.1`, which means this machine only. To reach an app from other devices, set `HOST_BIND_IP` in `compose/monitoring/.env` to the server's LAN IP and start the project again.

<!-- app -->
Prometheus collects numbers about your server and containers every few seconds and stores them as time series, so they can be graphed and alerted on.

- **In this kit:** It scrapes Node Exporter and cAdvisor (and the NVIDIA exporter when enabled) and keeps 30 days by default (`PROMETHEUS_RETENTION`). After editing `config/prometheus/prometheus.yml`, reload it with `docker kill -s HUP prometheus`.
- **Open it:** <http://127.0.0.1:9090>
- **Your data:** `appdata/prometheus/` holds the collected metrics.
- **Learn more:** [prometheus.io](https://prometheus.io)
<!-- /app -->

## Other apps in this project

- [Grafana](../grafana/info.md): Dashboards
- [Uptime Kuma](../uptime-kuma/info.md): Uptime monitor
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
