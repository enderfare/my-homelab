# Logs and host statistics: Dozzle and Beszel

**Dozzle** shows live container logs in the browser. **Beszel** shows CPU, memory, disk and per-container statistics with alerts, without any dashboard setup. They complement Dockge (control) and Uptime Kuma (availability), and Beszel is a lighter alternative to Prometheus and Grafana, which stay available.

## How Docker access is siloed

Both tools need to read the Docker API, and a `:ro` mount of `docker.sock` does not limit it: the flag only protects the socket file, while the API still accepts create and delete calls. Each project therefore runs its own `tecnativa/docker-socket-proxy`:

- the proxy is the only container that holds the socket, and it allows only GET requests (containers and info for Dozzle; containers, images and info for Beszel);
- it sits on an `internal` Compose network: no internet access, no published port, and only the tool that needs it is attached;
- neither Dozzle nor Beszel is on the shared `observability` network, so no other project can reach them, and neither publishes anything beyond `127.0.0.1` unless you change `HOST_BIND_IP`.

A test fails if any other service starts mounting the Docker socket (Dockge is the one intentional exception).

## Dozzle

Run `./homelab up dozzle` and open `http://127.0.0.1:8084`.

Logs can contain tokens and passwords, so keep Dozzle on localhost, or enable its login before you expose it to your network:

```bash
docker run --rm amir20/dozzle generate admin --password 'choose-a-password' --email you@example.org > appdata/dozzle/users.yml
```

Then add `DOZZLE_AUTH_PROVIDER=simple` to `compose/dozzle/.env`, run `./homelab up dozzle`, and set `HOST_BIND_IP` if you want LAN access. Dozzle's start/stop actions and shell access stay off, and the proxy would refuse them anyway.

## Beszel

1. `./homelab bootstrap` generates the administrator password (`BESZEL_USER_PASSWORD` in `compose/beszel/.env`), the hub's SSH key pair and the agent's copy of the public key.
2. `./homelab up beszel`, then `./homelab beszel-register` once. It adds the bundled agent as the system "homelab" (host `beszel-agent`, port 45876), the same as the "Add system" form, and does nothing if it is already there. The setup wizard runs it for you.
3. Open `http://127.0.0.1:8090` and sign in with `BESZEL_USER_EMAIL` and the generated password. Sign-up is otherwise closed.

Notes:

- The `data/` disk shows up as an extra disk through an empty `data/.beszel` folder, so the agent can report its usage without seeing any files.
- The agent runs on a bridge network, so its network graph shows the container's interface rather than the host's. For exact host interface statistics Beszel recommends host networking, which gives up part of this isolation.
- Do not create a `config.yml` in `appdata/beszel/hub` unless you want that file to be the source of truth: the hub deletes every system that is not listed in it.
- Uptime Kuma cannot reach either tool, by design. Beszel can alert you if the agent stops reporting, and both containers restart automatically.
