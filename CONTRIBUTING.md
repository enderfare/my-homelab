# Contributing

1. Fork the repository and create a feature branch.
2. Keep credentials, generated `.env` files, personal media paths and runtime data out of commits.
3. Prefer project-local `.env.example` variables with safe defaults.
4. Add or update docs when changing ports, networks, volumes, environment variables or backup requirements.
5. Run `bash -n` on scripts, `shellcheck` where available, Python unit tests and `./homelab validate` on a Docker host.
6. Do not add images with floating tags without documenting the image-lock workflow.
7. Do not expose admin/database interfaces publicly in defaults.
8. Submit a pull request describing test results and any manual setup still required.
