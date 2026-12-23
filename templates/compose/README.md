# Compose service

A language-neutral starting point for deploying an existing container image with Docker Compose. The example serves a generated page with BusyBox, binds to localhost, runs as an unprivileged user, uses a read-only root filesystem, and stores content in a named volume. It demonstrates a development setup; it is not a complete production security plan.

## Requirements and quick start

Requires Docker Compose v2.20 or later, Make, Python 3, and curl. Nix and devenv are optional. Docker Compose is the deployment tool; it works without Nix.

```sh
cp .env.example .env
make up
curl http://127.0.0.1:8080/
make status
make logs
make down
```

`make down` and `make clean` stop containers while preserving named volumes. Set `HTTP_PORT` in `.env` to change the host port. If devenv is installed but you want Make to use system tools, run `make DEVENV=0 <target>`.

For Docker Desktop on WSL 2, enable WSL integration for the distro that contains the project and check `docker info` there. The runtime test expects published ports on the selected engine to be reachable from `127.0.0.1`; an SSH or other remote Docker context may not meet that requirement.

## Without devenv

Nothing here needs Nix. Install Docker with Compose v2.20 or later, Make, Bash, Python 3 and curl from the system's packages, then run the same targets; `make ci` is the same entry point and validates the configuration without a running daemon:

```sh
make ci
```

If devenv is installed but you want the system tools, use `make DEVENV=0 <target>`. Git hooks come from devenv, so without it there are none: run `make ci` before pushing.

## Validate and test

`make check` validates the resolved Compose configuration, including interpolation, localhost binding, image, healthcheck, user, filesystem permissions, capabilities, and storage. It uses explicit config and environment inputs and does not need a running daemon.

`make test` runs the isolated runtime smoke test when a local Docker daemon is available. It uses a unique Compose project, asks Docker to allocate a host port, checks the HTTP response and health, writes a marker to persistent storage, recreates the container, and confirms the marker remains. Cleanup is scoped to that test project. To require the daemon instead of allowing a skip, use `REQUIRE_DOCKER=1 make test-runtime`. The test uses the Docker context named by `DOCKER_TEST_CONTEXT` (default `default`); on macOS, set it to your engine's context, for example `desktop-linux` or `colima`.

## Configure and adapt

`.env.example` contains non-sensitive values. Copy it to the ignored `.env` file for local interpolation. Do not store credentials in either example file; use a deployment secret manager or protected secret files for real credentials.

The image is pinned to the `busybox:1.38.0` version tag. Tags are readable but can be repointed; use a digest when byte-for-byte image identity is required. Review upstream changes, update the image in `compose.yaml`, then run `make pull`, `make check`, and `make test`.

To adapt the example, replace the image, command, port, healthcheck, and volume with the service's documented configuration. Plan backups and recovery for persistent data. Add a database, proxy, TLS, monitoring, or backup tooling only when the service needs it. Podman Compose is not currently tested, so compatibility is not claimed.
