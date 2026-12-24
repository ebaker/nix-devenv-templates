# Docker Compose add-on

This add-on adds Docker Compose files to an existing project: shared settings in `compose.yaml`, development and test settings in `compose.override.yaml`, and production settings in `compose.production.yaml`. It does not replace the project's Makefile, CI workflow or other files. For a project that only deploys existing images, initialize `base` and apply this add-on there.

Added from the [`docker-compose-addon` add-on](https://github.com/ebaker/nix-devenv-templates/tree/main/templates/docker-compose-addon) in nix-devenv-templates.

## Requirements

Docker with the Compose plugin (`docker compose`, not the old standalone `docker-compose`), version 2.18 or later (for the `!reset` tag), installed on the system rather than in the project, because the CLI talks to the system's daemon.

- NixOS: `virtualisation.docker.enable = true;` (the package includes the Compose plugin).
- Other Linux: Docker Engine with the `docker-compose-plugin` package.
- macOS: Docker Desktop, or Colima with the Docker CLI and Compose plugin.
- Windows: Docker Desktop with WSL integration enabled for the distro that holds the project.

The add-on has no devenv module: devenv shells keep the system `PATH`, so `docker` works inside them too.

## Add it to a project

From the project root:

```sh
nix flake init -t github:ebaker/nix-devenv-templates#docker-compose-addon
```

This writes `compose.yaml`, `compose.override.yaml`, `compose.production.yaml`, `.env.example` and this guide. If the project already has `compose.yaml` or `.env.example`, `nix flake init` stops with an error, but only after writing the other files, and `docker compose` reads `compose.override.yaml` automatically. Remove the files it added with `git rm -f` (it stages them; `git status` lists them), initialize the add-on in an empty directory instead, and merge its files into the project's, renaming the `web` service to the project's own:

```sh
d="$(mktemp -d)" && (cd "$d" && nix flake init -t github:ebaker/nix-devenv-templates#docker-compose-addon) && echo "$d"
```

`.env` holds local values and must not be committed. Projects from these templates already ignore it; otherwise add `.env`, `.env.*` and `!.env.example` to `.gitignore`.

Tell coding agents about the add-on: the host project's `AGENTS.md` does not mention it. Add a line such as: "Docker Compose: see `DOCKER-COMPOSE.md`; check with `make compose-check`; credentials go in Compose secrets, not `.env` or the Compose files."

## The Compose files

| File | Holds | Used by |
|---|---|---|
| `compose.yaml` | What every environment shares: image or build, user, healthcheck, ports, volumes | every command |
| `compose.override.yaml` | Development and test settings | `docker compose ...`, which reads it automatically |
| `compose.production.yaml` | Production settings: restart policy, log rotation, resource limits (commented out until sized) | `docker compose -f compose.yaml -f compose.production.yaml ...`, which skips the override |

Put a setting in `compose.yaml` only when every environment needs it. `docker compose config` prints the merged result; add the production `-f` flags to see the production configuration.

The example service serves a small page with BusyBox and shows which environment it runs in. It runs as an unprivileged user under a minimal init, with a read-only root filesystem and no capabilities, binds to `127.0.0.1`, and keeps its data in a named volume. Keep those defaults when you replace it.

## Run it

```sh
cp .env.example .env              # optional: change HTTP_PORT
docker compose up -d --wait       # development
curl http://127.0.0.1:8080/       # or the HTTP_PORT you set
docker compose down               # stops it and keeps the named volume
```

For live reload in development, bind-mount the source directory (not the project root, which holds `.env` and `.git`) into the container in `compose.override.yaml`. devenv suggests its dotenv integration once `.env` exists; leave it off, because Compose reads `.env` itself.

Production, on the machine that runs it:

```sh
docker compose -f compose.yaml -f compose.production.yaml config   # review the merged configuration
docker compose -f compose.yaml -f compose.production.yaml up -d --wait
```

On that machine, set `COMPOSE_FILE=compose.yaml:compose.production.yaml` in `.env` so every `docker compose` command (`ps`, `logs`, `pull`, `up`, `down`) uses the production files. Without it, a plain `docker compose up` adds the development override and, once the service uses `build: .`, builds on the server.

The port stays bound to `127.0.0.1` in production too, which suits a reverse proxy (Caddy, nginx, Traefik) installed on the same machine. A proxy that runs as another Compose service reaches the app over the Compose network instead: then remove `ports` in production (`ports: !reset []` in `compose.production.yaml`). Set `HTTP_BIND=0.0.0.0` in the machine's `.env` only when the service itself should accept connections from other hosts. Host firewalls such as ufw and firewalld do not protect a published port: Docker routes its traffic before their rules apply ([Docker and ufw](https://docs.docker.com/engine/network/packet-filtering-firewalls/)).

## Use your own image

Replace the example service with your application. To build it from the project, replace `image:` with `build: .` and add a `Dockerfile`:

- Use a multi-stage build: compile or install dependencies in one stage and copy only the result into a small runtime stage.
- Pin the base images to a version tag (or a digest for byte-for-byte identity).
- Run as a non-root `USER`, then delete `user:` from `compose.yaml`: it overrides the image's user and is only there for BusyBox.
- Give the service a health endpoint and point the `healthcheck` at it with a command the image has. The check runs inside the container, and slim images such as `python:*-slim` have no `wget`: `["CMD", "python", "-c", "import urllib.request; urllib.request.urlopen('http://127.0.0.1:8080/healthz', timeout=2)"]`.
- Create the data directory in the image, owned by that user, and mount the named volume there. Use `tmpfs` for scratch space such as `/tmp`, which the read-only root filesystem otherwise blocks.
- Add a `.dockerignore` that excludes `.git`, `.env`, `.devenv`, `.direnv` and build output (`node_modules`, `.venv`, `target`, ...).

The [`typescript-nextjs` template's Dockerfile](https://github.com/ebaker/nix-devenv-templates/blob/main/templates/typescript-nextjs/Dockerfile) is a worked multi-stage build with a non-root `USER`; it does not apply the Compose hardening above.

For production, build and push a versioned image in CI, and have `compose.production.yaml` run that exact image instead of building on the server:

```yaml
services:
  web:
    image: registry.example.com/my-app:1.2.3
    build: !reset null # run the pushed image, never a build on the server
```

Without `build: !reset null`, a failed pull (not logged in, tag not pushed) makes Compose build from whatever is on the server instead.

Put application settings in `environment:` per file. Keep credentials out of these files and `.env`: use [Compose secrets](https://docs.docker.com/compose/how-tos/use-secrets/), which Compose mounts as files under `/run/secrets/` with the host file's owner and mode, so the service's user must be able to read them. Keep the secret files out of Git, or encrypt them with the [`secrets-sops-addon`](https://github.com/ebaker/nix-devenv-templates/tree/main/templates/secrets-sops-addon).

## Integrate with project CI

Keep the project's existing CI workflow and `make ci` entry point. Add thin targets to its Makefile and include the configuration check in `ci`; it needs the Docker CLI but no running daemon:

```make
.PHONY: compose-check up down logs reset

compose-check: ## Validate the development and production Compose files (no daemon needed)
	docker compose config --quiet
	docker compose -f compose.yaml -f compose.production.yaml config --quiet
up: ## Build and start the development stack
	docker compose up -d --wait --build
down: ## Stop the stack and keep its named volumes
	docker compose down
logs: ## Follow the logs
	docker compose logs -f
reset: ## Stop the stack and DELETE its named volumes
	docker compose down --volumes

ci: compose-check
```

These targets are for development. Production runs on its own machine with the commands in [Run it](#run-it); on a development machine it would share the development stack's named volume. Docker comes from the system, so these targets call it directly rather than through devenv. If the project already has Docker targets such as `up` or `down`, keep them and add only `compose-check`: Make would replace their recipes. `make ci` now needs the Docker CLI, so list Docker in the project README's requirements and "Without devenv" section. GitHub's Ubuntu runners include Docker and Compose. Tests that start containers should use their own project name (`docker compose -p <name>`) and remove only that project's resources.

## Without devenv

Nothing here needs devenv or Nix: install the [requirements](#requirements) and use the same commands and Make targets.

## Notes

- `docker compose down` keeps named volumes; `down --volumes` deletes them. Back up volumes that hold real data before upgrading images or the database inside them.
- Podman Compose is not tested.
