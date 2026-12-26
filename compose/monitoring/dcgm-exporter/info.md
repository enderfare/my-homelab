# NVIDIA DCGM Exporter

> GPU metrics (optional). Part of the **Monitoring: Prometheus, Grafana, Uptime Kuma and exporters** project.

| | |
|---|---|
| **App** | NVIDIA DCGM Exporter |
| **Container** | `dcgm-exporter` |
| **Project** | [`monitoring`](../info.md): Prometheus, Grafana, Uptime Kuma, Node Exporter, cAdvisor, NVIDIA DCGM Exporter |
| **Start it** | `./homelab up monitoring` (starts the whole project) |
| **Settings** | `compose/monitoring/.env`, created by `./homelab bootstrap` |

<!-- app -->
The DCGM Exporter (NVIDIA Data Center GPU Manager) reports GPU load, memory use and temperature to Prometheus, so you can graph how hard the GPU is working.

- **In this kit:** Optional: it only starts with the Compose `gpu` profile and needs an NVIDIA GPU with the NVIDIA container toolkit (`docs/NVIDIA.md`).
- **Your data:** Nothing to keep.
- **Learn more:** [github.com/NVIDIA/dcgm-exporter](https://github.com/NVIDIA/dcgm-exporter)
<!-- /app -->

## Other apps in this project

- [Prometheus](../prometheus/info.md): Metrics database
- [Grafana](../grafana/info.md): Dashboards
- [Uptime Kuma](../uptime-kuma/info.md): Uptime monitor
- [Node Exporter](../node-exporter/info.md): Host metrics
- [cAdvisor](../cadvisor/info.md): Container metrics

## Good to know

- Dozzle and Beszel (`dozzle`, `beszel`) are alternatives for logs and quick host statistics; they are kept off the shared network on purpose.

## More

- [Project overview](../info.md): every app in this project.
- [README](../../../README.md): how to install and run the whole kit.
- [docs/ARCHITECTURE.md](../../../docs/ARCHITECTURE.md)
- [docs/MUSIC-TRACKING-ANIME.md](../../../docs/MUSIC-TRACKING-ANIME.md)
