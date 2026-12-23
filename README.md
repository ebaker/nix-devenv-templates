# nix-devenv-templates

Project starters for Nix packages and modules, Docker Compose services, and application development with [devenv](https://devenv.sh).

![nextjs canary](https://github.com/ebaker/nix-devenv-templates/actions/workflows/nextjs-canary.yml/badge.svg)
![typescript-vite canary](https://github.com/ebaker/nix-devenv-templates/actions/workflows/typescript-vite-canary.yml/badge.svg)
![check](https://github.com/ebaker/nix-devenv-templates/actions/workflows/check.yml/badge.svg)

## Create a project

On Linux and WSL, follow [devenv's setup guide](https://devenv.sh/getting-started/) to install Nix and devenv.

On macOS without Nix, install [Determinate Nix](https://docs.determinate.systems/getting-started/individuals/) with its macOS installer. Open a new terminal, then install devenv:

```sh
nix profile install nixpkgs#devenv
nix --version
devenv --version
```

Determinate Nix enables flakes and the `nix` command. direnv is optional. To install and enable it for the default macOS zsh:

```sh
brew install direnv
echo 'eval "$(direnv hook zsh)"' >> ~/.zshrc
```

Restart the terminal after adding the hook. If you prefer Nix for direnv, use `nix profile install nixpkgs#direnv` instead of Homebrew.

Choose a template, initialize Git, then initialize the project from this flake:

```sh
mkdir my-python-project
cd my-python-project
git init
nix flake init -t github:ebaker/nix-devenv-templates#python
make ci
```

Use any standalone template name from the table below in place of `python`. For `typescript-vite` and `typescript-nextjs`, run `make bootstrap` before the other project commands. For `nix`, run `make init` first to create both Nix lockfiles.

The first devenv shell creates `devenv.lock`; commit it with the project. The Nix template also creates a project `flake.lock` with `make init`; commit that too. Commit language lockfiles such as `pnpm-lock.yaml`, `Cargo.lock`, and `uv.lock`. This repository keeps its own root `flake.lock` to pin the template flake's inputs, while template directories do not ship generated `flake.lock` or `devenv.lock` files.

`make` targets enter devenv automatically when it is installed. For an interactive environment, run `devenv shell`; with direnv, run `direnv allow` once per project. Replace the example code, update `AGENTS.md` with the project's purpose and conventions, and run `make ci` before sharing changes.

## Without Nix

Creating a project needs Nix (`nix flake init`). After that, collaborators and CI jobs without Nix can clone the project, install the tools listed in its README's "Without devenv" section, and run `make ci`: the Makefile runs tools from `PATH` when devenv is not installed. Version files such as `.python-version`, `.nvmrc` and `rust-toolchain.toml` carry the same versions as `devenv.nix`, so version managers and CI setup actions pick them up. Devenv stays the recommended path.

This covers every standalone template except `nix`, which packages software with Nix and needs it by design. Git hooks come from devenv, so without it there are none; `make ci` is the check to run before pushing. This repository tests the path with `make test-plain` (tools from `nix shell` standing in for a system install) and, for `python`, `typescript` and `rust`, with a CI job that uses the regular installers and no Nix.

## Standalone templates

| Template | Starting point |
|---|---|
| `base` | Minimal devenv project with shared project files, hooks, and CI, to add a language to |
| `nix` | Reusable Nix package, NixOS service module, and Home Manager module |
| `compose` | Language-neutral Docker Compose service with private binding and persistent data |
| `python` | Python 3.15, uv, pytest, Ruff, and ty |
| `typescript` | Node 26, pnpm, TypeScript 7, Biome, and `node --test` |
| `typescript-vite` | React, TypeScript, Vite, and a component test |
| `typescript-nextjs` | Next.js, Postgres, migrations, and unit and database tests |
| `rust` | Rust binary crate with Clippy and rustfmt |
| `godot-dotnet` | Godot 4.8 Mono, .NET 10, 2dog xUnit, and export presets |

List registered templates with:

```sh
nix flake init -t github:ebaker/nix-devenv-templates
```

Run that command in an empty scratch directory to see the choices; it initializes the empty default template and writes `.gitkeep`. To initialize a project directly, add `#<template>` to the URL as shown above.

## Add-ons

Add-ons layer onto an existing project and keep its main files. Initialize one from the project root, then follow its guide to import the devenv module and merge any project configuration:

- `secrets`: SOPS and age encryption for application secrets; see [`SECRETS.md`](templates/secrets/SECRETS.md).
- `typescript-addon-playwright`: Playwright Test and browser automation in `.playwright/`; see [`PLAYWRIGHT-TYPESCRIPT.md`](templates/typescript-addon-playwright/PLAYWRIGHT-TYPESCRIPT.md).
- `python-addon-playwright`: Python Playwright tests and automation in `.playwright-python/`; see [`PLAYWRIGHT-PYTHON.md`](templates/python-addon-playwright/PLAYWRIGHT-PYTHON.md).
- `shell-addon`: ShellCheck and shfmt for shell scripts; see [`SHELL-SCRIPTS.md`](templates/shell-addon/SHELL-SCRIPTS.md).

For a standalone browser automation project, start from `base` and add the Playwright add-on for the language you use.

## Working with coding agents

Each standalone project template includes `AGENTS.md` with its commands, conventions, and test locations. `CLAUDE.md` points to the same instructions. Add-on guides explain how to integrate them into a host project.

When asking an agent to start a project, name the template and ask it to initialize an empty directory with `nix flake init`, keep generated lockfiles, replace the example implementation, add or update a behavior test, and run `make ci`. For templates with `make bootstrap`, ask it to run that first.

## Maintaining this repository

| Command | Purpose |
|---|---|
| `make lint` | Check Nix formatting, Nix static analysis, workflow syntax, ShellCheck, template registration, and version agreement |
| `make check` | Evaluate templates and add-ons without building packages |
| `make init-test` | Initialize templates with `nix flake init` and verify expected files |
| `make test T=<name>` | Run one template's workflow in a disposable project |
| `make test-all` | Run all standalone template and add-on workflows |
| `make test-plain T=<name>` | Run a template's `make ci` without devenv, using Nix-provided tools in place of a system install |

Compose runtime tests use isolated resources. They can be skipped locally with `SKIP_DOCKER=1`; CI jobs requiring Docker should set `REQUIRE_DOCKER=1`. The optional Linux NixOS VM test is `RUN_NIXOS_VM=1 make test T=nix`.

Next.js and Vite bootstrap from their current upstream starters; weekly canary workflows check whether upstream changes break the bootstrap scripts. `make ci` is the provider-independent CI entry point for generated projects. Forgejo or another CI provider can call the same Make targets from a small provider-specific workflow.

See the repository [AGENTS.md](AGENTS.md) for template-maintenance conventions. Register standalone templates in `flake.nix`, this README, the root Makefile, and the test harness. Add-ons should use collision-safe files and focused overlay tests.
