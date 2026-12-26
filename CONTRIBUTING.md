# Contributing

1. Fork the repository and create a feature branch.
2. Keep credentials, generated `.env` files, personal media paths and runtime data out of commits.
3. Prefer project-local `.env.example` variables with safe defaults.
4. Add or update docs when changing ports, networks, volumes, environment variables or backup requirements.
5. Run `shellcheck -x homelab scripts/*.sh scripts/stack` (CI requires it to be clean), `python3 -m unittest discover -s tests` (needs PyYAML) and `./homelab validate` on a Docker host.
6. Do not add images with floating tags without documenting the image-lock workflow.
7. Do not expose admin/database interfaces publicly in defaults.
8. A new project needs a `compose/<name>/` directory, an entry in `scripts/projects.sh` plus a wizard description, and documented host ports that do not collide with other projects (`docs/PORTS.md`), and documentation: an `info.md` in its folder that explains, in plain language, what each of its apps is, plus one `info.md` per container in a folder of its own (`compose/<name>/<app>/info.md`) whose text is identical to the matching section of the project file. `tests/test_consistency.py`, `tests/test_info_files.py` and `tests/test_app_info_files.py` check all of this.
9. Submit a pull request describing test results and any manual setup still required.
