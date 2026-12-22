# nix-devenv-templates

Project starters built around [devenv](https://devenv.sh): Nix packages and modules, Compose deployments, and language projects.

![nextjs canary](https://github.com/ebaker/nix-devenv-templates/actions/workflows/nextjs-canary.yml/badge.svg)
![typescript-vite canary](https://github.com/ebaker/nix-devenv-templates/actions/workflows/typescript-vite-canary.yml/badge.svg)

## Quick start

On Linux or WSL, follow [devenv's installation guide](https://devenv.sh/getting-started/) to install Nix and devenv.

### macOS, starting without Nix

Install [Determinate Nix for macOS](https://docs.determinate.systems/getting-started/individuals/) using its macOS package installer. Open a new terminal, then install devenv in your user profile:

```sh
nix profile install nixpkgs#devenv
nix --version
devenv --version
```

Determinate Nix supports flakes and the `nix` command without extra feature flags. direnv is optional. Install it with `brew install direnv` or `nix profile install nixpkgs#direnv`, then [enable the hook for your shell](https://direnv.net/docs/hook.html). On the default macOS zsh, add `eval "$(direnv hook zsh)"` to `~/.zshrc` and restart the terminal.

In a project, run `direnv allow` once. Without direnv, run `devenv shell` for an interactive environment; `make` targets enter devenv automatically.

### Create a project

For example, create a Python project:

```sh
mkdir my-python-project
cd my-python-project
git init
nix flake init -t github:ebaker/nix-devenv-templates#python
make ci
```

Replace `python` with any standalone template from the table below.

The first devenv shell creates `devenv.lock`; commit it with the project. Also commit language lockfiles such as `pnpm-lock.yaml`. For the `nix` template, run `make init` to create both `flake.lock` and `devenv.lock` before running the other targets.

Make targets enter devenv automatically when it is installed, so `direnv allow` is optional. For an interactive shell, run `direnv allow` or `devenv shell`. Replace the example code, then update `AGENTS.md` with the project's purpose and conventions. `make ci` is the common validation command.

## Templates

| Template | Includes |
|---|---|
| `base` | Minimal devenv project with git hooks, CI and shared project files |
| `nix` | Reusable Nix package, NixOS service module, Home Manager module and optional Linux VM test |
| `compose` | Language-neutral Docker Compose service with private binding, healthcheck and persistent volume |
| `python` | Python 3.15, venv, pip, uv, ruff, ty and pytest |
| `typescript` | Node 26 LTS, pnpm, TypeScript 7, Biome and `node --test` |
| `typescript-vite` | React, TypeScript and Vite, scaffolded from current `create-vite` |
| `typescript-nextjs` | Next.js and Postgres, scaffolded from current `create-next-app` |
| `rust` | Rust toolchain, clippy, rustfmt and rust-analyzer |
| `godot-dotnet` | Godot 4.7.2 Mono, .NET 10, 2dog xUnit tests, and Windows, Linux and macOS export presets |

`nix flake init -t github:ebaker/nix-devenv-templates` lists the available templates. A local checkout works too: `nix flake init -t ~/r/nix-devenv-templates#python`.

## Add-ons

Add-ons layer onto an existing devenv project and avoid replacing its main files.

- `secrets`: SOPS and age secrets injected for individual commands. Initialize it with `nix flake init -t github:ebaker/nix-devenv-templates#secrets`, then follow `SECRETS.md` to import the module and merge its ignore rules.
- `typescript-addon-playwright`: Playwright Test and direct browser automation under `.playwright/`. Initialize with `nix flake init -t github:ebaker/nix-devenv-templates#typescript-addon-playwright`, then import `devenv.playwright.nix` and follow `PLAYWRIGHT-TYPESCRIPT.md`.
- `python-addon-playwright`: Python Playwright tests and direct automation under `.playwright-python/`. Initialize with `nix flake init -t github:ebaker/nix-devenv-templates#python-addon-playwright`, then import `devenv.playwright-python.nix` and follow `PLAYWRIGHT-PYTHON.md`.

For a standalone browser automation project, start with `base` and add Playwright.

## Working with coding agents

Every template includes an `AGENTS.md` with its commands and project conventions. `CLAUDE.md` points to the same instructions. Codex and other agents that read `AGENTS.md` can use it directly.

When asking an agent to start a project, specify the template and ask it to initialize an empty directory, keep the generated lockfiles, replace the example implementation, and run `make ci`.

## Repository checks

These commands maintain and test this template repository:

| Command | What it does |
|---|---|
| `make lint` | Checks Nix formatting, statix, deadnix and GitHub Actions workflows |
| `make check` | Evaluates each template and add-on without building packages |
| `make init-test` | Initializes each template with `nix flake init` and checks its files |
| `make test T=<name>` | Runs one template's workflow in a disposable project |
| `make test-all` | Runs every standalone template and add-on test |
| `make test-plain T=compose` | Runs a template's CI command without devenv; Nix provides the tools to model a system install |

Compose runtime tests use isolated disposable projects. They run when Docker is available and can be skipped with `SKIP_DOCKER=1`; CI jobs that require Docker should set `REQUIRE_DOCKER=1`. The NixOS VM test is optional: `RUN_NIXOS_VM=1 make test T=nix`.

## Notes

- `typescript-nextjs` and `typescript-vite` scaffold from current upstream starters during `make bootstrap`. Weekly canary workflows test those bootstrap scripts against upstream changes.
- `godot-dotnet` uses Godot 4.7.2 Mono and .NET 10. On WSL, Bubblewrap hides Docker Desktop's large mount list from headless Godot and test processes. Apple Silicon may compile Godot locally if the binary cache has no matching build.
- `nix` keeps NixOS modules and the VM test Linux-only. Home Manager checks use mocked option evaluation, not a complete Home Manager installation.
- `compose` deploys with ordinary Docker Compose and does not require Nix or devenv at runtime. Its default port binding is localhost-only. Production ingress, secrets, backups and hardening remain deployment-specific.
- Forgejo or another CI provider can run the same `make ci` target; provider workflows should stay thin.

## Contributing a template

Standalone templates live in `templates/<name>/`. Register one in `flake.nix`, the template table above, `TEMPLATES` in the root `Makefile`, `tests/run.sh` and `tests/flake-init.sh`. Add-ons use collision-safe files and a focused overlay test. Before submitting, run `make lint`, `make check`, `make init-test` and the relevant `make test T=<name>`.
