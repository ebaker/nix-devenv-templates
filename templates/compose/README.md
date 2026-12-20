# Compose service deployment

A small, language-neutral Docker Compose starter for adapting an existing containerized service. It serves a small generated page with BusyBox, binds only to localhost by default, runs as an unprivileged user with a read-only root filesystem and persists content in a named volume. This is a development example, not a production-secure deployment.

## Start and stop

Requires Docker Compose v2.17 or later and Python 3 for `make check`. The runtime test uses `up --wait --wait-timeout`; configuration checks use `config --format json`. Without Nix, install Docker Compose v2, Python 3, curl, and make.

With Docker Compose alone:

```sh
cp .env.example .env
make up
curl http://127.0.0.1:8080/
make status
make logs
make down
```

With Nix/devenv, run `direnv allow` or `devenv shell`; the same Make targets work. Nix is optional for deployment. If devenv is installed but you want Make to use the system Docker CLI, use `make DEVENV=0 up`. `make down` and `make clean` preserve named volumes; do not remove those volumes until their contents have been backed up or are no longer needed.

On Windows with WSL 2 and Docker Desktop, enable the WSL 2 engine and [WSL integration](https://docs.docker.com/desktop/features/wsl/) for the exact distro holding this project. Verify the connection with `docker info` from that distro. If Docker Engine instead runs in a separate WSL distro, Docker's [SSH context](https://docs.docker.com/engine/security/protect-access/) is the safer remote connection pattern; the service's published ports are then on the engine distro, so the local runtime smoke test needs a reachable URL for that host.

## Configuration and image updates

Copy `.env.example` to `.env` and set `HTTP_PORT`. Compose reads `.env` for interpolation. `.env` is ignored by Git. Never put credentials in `.env.example`; use a deployment secret manager or protected environment-specific secret files for real secrets, and restrict access to them.

The image uses the version tag `busybox:1.37.0`. A version tag makes updates readable but can be repointed upstream; use an immutable `busybox@sha256:…` digest when you need byte-for-byte image identity. Update it deliberately in `compose.yaml`, inspect upstream release notes, then run `make pull`, `make check`, and `make test`. The default port is bound to `127.0.0.1`, so it is not reachable from other hosts. If a reverse proxy needs access, configure a deliberate private network and firewall policy rather than binding publicly by default.

## Checks and adapting

`make check` runs `docker compose config --format json` and validates the service, interpolated ports, private binding, image, healthcheck, user, read-only filesystem, capabilities and named volume. It needs the Docker Compose CLI but no daemon. The validator pins the Compose file, project directory, project name and environment file, and ignores ambient Compose files, variables and overrides.

`make test` runs an isolated smoke test when the default local Docker daemon is available. Set `DOCKER_TEST_CONTEXT=desktop-linux` to select another local context explicitly; the test never chooses a context automatically. It uses an explicit Compose file and project, asks Docker to allocate a free host port, waits up to 30 seconds for health, checks HTTP behavior, writes a marker as the unprivileged service user, runs normal `down`, then recreates the container and confirms the marker persists. Cleanup removes only that uniquely named test project and its test volume. `REQUIRE_DOCKER=1 make test-runtime` fails instead of skipping when a daemon is required, as in CI. The local HTTP check requires the selected engine's published port to be reachable at `127.0.0.1`; remote contexts may not meet that requirement.

The runtime test uses a local daemon. With an SSH Docker context, published ports belong to the remote engine host and the local `curl` check cannot assume `127.0.0.1` reaches them. Use a reachable remote host URL or a local Docker Desktop WSL integration for this test.

To adapt this template, replace the `web` image, command, ports, healthcheck and named volume with the service's documented settings. Keep persistent data explicit and arrange backups before upgrading or migrating a stateful service. Add a database, proxy, TLS, monitoring or backup tools only when the service needs them.

This example's public image and localhost binding are convenient defaults, not a complete production security plan. Production deployments need service-specific authentication, secret management, patching, resource limits, host firewall rules, backups and a recovery test. Podman Compose may accept this standard configuration, but this template does not claim Podman compatibility because it has not been tested here.
