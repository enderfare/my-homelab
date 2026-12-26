# cAdvisor

> Container metrics. Part of the **Monitoring: Prometheus, Grafana, Uptime Kuma and exporters** project.

| | |
|---|---|
| **App** | cAdvisor |
| **Container** | `cadvisor` |
| **Project** | [`monitoring`](../info.md): Prometheus, Grafana, Uptime Kuma, Node Exporter, cAdvisor, NVIDIA DCGM Exporter |
| **Start it** | `./homelab up monitoring` (starts the whole project) |
| **Settings** | `compose/monitoring/.env`, created by `./homelab bootstrap` |

<!-- app -->
cAdvisor reports how much CPU, memory and disk I/O each container uses, to Prometheus.

- **In this kit:** No web interface is published. It runs privileged, as it must to read container statistics.
- **Your data:** Nothing to keep.
- **Learn more:** [github.com/google/cadvisor](https://github.com/google/cadvisor)
<!-- /app -->

## Other apps in this project

- [Prometheus](../prometheus/info.md): Metrics database
- [Grafana](../grafana/info.md): Dashboards
- [Uptime Kuma](../uptime-kuma/info.md): Uptime monitor
- [Node Exporter](../node-exporter/info.md): Host metrics
- [NVIDIA DCGM Exporter](../dcgm-exporter/info.md): GPU metrics (optional)

## Good to know

- Dozzle and Beszel (`dozzle`, `beszel`) are alternatives for logs and quick host statistics; they are kept off the shared network on purpose.

## More

- [Project overview](../info.md): every app in this project.
- [README](../../../README.md): how to install and run the whole kit.
- [docs/ARCHITECTURE.md](../../../docs/ARCHITECTURE.md)
- [docs/MUSIC-TRACKING-ANIME.md](../../../docs/MUSIC-TRACKING-ANIME.md)
