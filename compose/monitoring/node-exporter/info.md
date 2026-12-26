# Node Exporter

> Host metrics. Part of the **Monitoring: Prometheus, Grafana, Uptime Kuma and exporters** project.

| | |
|---|---|
| **App** | Node Exporter |
| **Container** | `node-exporter` |
| **Project** | [`monitoring`](../info.md): Prometheus, Grafana, Uptime Kuma, Node Exporter, cAdvisor, NVIDIA DCGM Exporter |
| **Start it** | `./homelab up monitoring` (starts the whole project) |
| **Settings** | `compose/monitoring/.env`, created by `./homelab bootstrap` |

<!-- app -->
Node Exporter reports the host machine's CPU, memory, disk and network numbers to Prometheus.

- **In this kit:** No web interface. It reads the host's `/proc` and `/sys` and a read-only view of the filesystem.
- **Your data:** Nothing to keep.
- **Learn more:** [github.com/prometheus/node_exporter](https://github.com/prometheus/node_exporter)
<!-- /app -->

## Other apps in this project

- [Prometheus](../prometheus/info.md): Metrics database
- [Grafana](../grafana/info.md): Dashboards
- [Uptime Kuma](../uptime-kuma/info.md): Uptime monitor
- [cAdvisor](../cadvisor/info.md): Container metrics
- [NVIDIA DCGM Exporter](../dcgm-exporter/info.md): GPU metrics (optional)

## Good to know

- Dozzle and Beszel (`dozzle`, `beszel`) are alternatives for logs and quick host statistics; they are kept off the shared network on purpose.

## More

- [Project overview](../info.md): every app in this project.
- [README](../../../README.md): how to install and run the whole kit.
- [docs/ARCHITECTURE.md](../../../docs/ARCHITECTURE.md)
- [docs/MUSIC-TRACKING-ANIME.md](../../../docs/MUSIC-TRACKING-ANIME.md)
