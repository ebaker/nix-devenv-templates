# Compose service

A language-neutral starting point for deploying an existing container image with Docker Compose. The example serves a generated page with BusyBox, binds to localhost, runs as an unprivileged user, uses a read-only root filesystem, and stores content in a named volume. It demonstrates a development setup; it is not a complete production security plan.

Created from the [`compose` template](https://github.com/ebaker/nix-devenv-templates/tree/main/templates/compose) in nix-devenv-templates.

## Set up from the template

> [!NOTE]
> One-time steps for whoever creates the project. Delete this section afterwards.

```sh
mkdir my-service && cd my-service
git init
nix flake init -t github:ebaker/nix-devenv-templates#compose
make ci
```

1. Commit the template files, and `devenv.lock` if you use devenv. Commit messages follow [Conventional Commits](https://www.conventionalcommits.org), for example `git commit -m "chore: initialize project from template"`.
2. [Adapt the example](#configure-and-adapt) to your service, and replace the title and description above with your project's.
3. Update `AGENTS.md` with the service's purpose and conventions.

## Requirements

Docker Compose v2.20 or later, Make, Bash, Python 3 and curl. Nix and devenv are optional: Docker Compose is the deployment tool, and every target works with the system's tools.

For Docker Desktop on WSL 2, enable WSL integration for the distro that contains the project and check `docker info` there.

## Get started

```sh
cp .env.example .env
make up
curl http://127.0.0.1:8080/
make status
make logs
make down
```

`make down` and `make clean` stop containers while preserving named volumes. Set `HTTP_PORT` in `.env` to change the host port.

## Commands and tests

- `make up`, `make down`, `make restart`, `make status` and `make logs` manage the service; `make pull` pulls the pinned image.
- `make check` validates the resolved Compose configuration, including interpolation, localhost binding, image, healthcheck, user, filesystem permissions, capabilities and storage. It uses explicit config and environment inputs and does not need a running daemon. `make ci` runs it.
- `make test` runs the isolated runtime smoke test when a local Docker daemon is available. It uses a unique Compose project, asks Docker to allocate a host port, checks the HTTP response and health, writes a marker to persistent storage, recreates the container, and confirms the marker remains. Cleanup is scoped to that test project.
- `make commit-check` checks that commit messages follow [Conventional Commits](https://www.conventionalcommits.org): by default the commits not yet on `origin/main`, or `RANGE=<rev-range>`. devenv's commit-msg hook checks each message as you commit, and CI checks the pushed commits.

To require the daemon instead of allowing a skip, use `REQUIRE_DOCKER=1 make test-runtime`. The test uses the Docker context named by `DOCKER_TEST_CONTEXT` (default `default`); on macOS, set it to your engine's context, for example `desktop-linux` or `colima`. It expects published ports to be reachable from `127.0.0.1`, which an SSH or other remote Docker context may not provide.

## Project layout

- `compose.yaml`: the service, its pinned image, healthcheck and volume.
- `.env.example`: non-sensitive settings to copy into the ignored `.env`.
- `scripts/check.sh`, `scripts/test-runtime.sh`: the configuration check and runtime smoke test.
- `devenv.nix`, `devenv.yaml`: the optional development environment and git hooks.

## Configure and adapt

`.env.example` contains non-sensitive values. Copy it to the ignored `.env` file for local interpolation. Do not store credentials in either file; use a deployment secret manager or protected secret files for real credentials.

The image is pinned to a version tag in `compose.yaml`. Tags are readable but can be repointed; use a digest when byte-for-byte image identity is required. To update it, review upstream changes, change the image in `compose.yaml`, then run `make pull`, `make check` and `make test`.

To adapt the example, replace the image, command, port, healthcheck and volume with the service's documented configuration. Plan backups and recovery for persistent data. Add a database, proxy, TLS, monitoring or backup tooling only when the service needs it.

## Without devenv

Nothing here needs Nix. Install the [requirements](#requirements) from the system's packages and run the same targets; `make ci` is the same entry point. If devenv is installed but you want Make to use the system tools, run `make DEVENV=0 <target>`. Git hooks come from devenv, so without it there are none: run `make ci` before pushing.

Optional: [convco](https://github.com/convco/convco) for `make commit-check` (`cargo install convco`, Homebrew's `convco`, or a release binary). Without devenv there is no commit-msg hook, so CI's check is what enforces commit messages.

## Notes

- Podman Compose is not tested, so compatibility is not claimed.
