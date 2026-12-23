<p align="center">
  <img src=".github/readme-banner.png" alt="Nix devenv templates: built for humans, ready for agents. Every project runs the same make ci locally and in CI." width="100%">
</p>

# nix-devenv-templates

Project templates for [devenv](https://devenv.sh). Built for humans. Ready for agents.

[![check](https://github.com/ebaker/nix-devenv-templates/actions/workflows/check.yml/badge.svg)](https://github.com/ebaker/nix-devenv-templates/actions/workflows/check.yml)

These are the templates I use to start projects with coding agents. Without a defined setup, agents tend to structure and check each project differently, and to install tools system-wide. In these templates every tool is declared in the project's `devenv.nix`, so installs stay inside the project, and every check runs through the same `make ci`.

You can use them as they are or adapt individual parts.

## Why these templates

- **One entry point.** Every project has `make ci`, which runs the same checks on your machine and in CI.
- **Nix optional for collaborators.** Creating a project uses Nix, but after that anyone can install the usual tools for the language and run the same `make ci`. See [Without Nix](#without-nix).
- **Ready for coding agents.** Each project ships an `AGENTS.md` (and a `CLAUDE.md` pointing to it) with its commands, conventions and test locations.
- **Project-local tools.** Tools are declared in the project's `devenv.nix` rather than installed system-wide, so an agent can add what it needs without changing the rest of your machine.
- **Pinned and reproducible.** Tool versions are set in `devenv.nix` and the ecosystem's version file, and a check keeps them in agreement. Generated projects commit their lockfiles.
- **Conventional Commits.** Commit messages are checked by a devenv hook as you commit and again in CI.
- **Safe defaults.** Servers and published ports bind to localhost; deleting data is a separate, clearly named target.
- **Tested.** CI initializes every template and runs its real workflow with devenv on Linux and macOS, and runs `make ci` without Nix on Linux.

## Quick start

With Nix and devenv installed (see [Prerequisites](#prerequisites)):

```sh
mkdir my-project && cd my-project
git init
nix flake init -t github:ebaker/nix-devenv-templates#python
make ci
```

Use any template name from the table below in place of `python`. Two need one more step before the others: run `make bootstrap` for `typescript-vite` and `typescript-nextjs`, and `make init` for `nix`. Each project's README covers the rest.

## Templates

| Template | Starting point |
|---|---|
| [`base`](templates/base/README.md) | Minimal devenv project with hooks and CI, to add a language to |
| [`nix`](templates/nix/README.md) | Reusable Nix package, NixOS service module and Home Manager module |
| [`compose`](templates/compose/README.md) | Language-neutral Docker Compose service with private binding and persistent data |
| [`python`](templates/python/README.md) | Python with uv, pytest, Ruff and ty |
| [`typescript`](templates/typescript/README.md) | Node with pnpm, TypeScript, Biome and `node --test` |
| [`typescript-vite`](templates/typescript-vite/README.md) | React, TypeScript and Vite with a component test |
| [`typescript-nextjs`](templates/typescript-nextjs/README.md) | Next.js and Postgres with migrations, unit and database tests |
| [`rust`](templates/rust/README.md) | Rust binary crate with Clippy and rustfmt |
| [`godot-dotnet`](templates/godot-dotnet/README.md) | Godot with C#, 2dog xUnit tests and export presets |

To list the templates with their descriptions without writing any files:

```sh
nix flake show github:ebaker/nix-devenv-templates
```

## Add-ons

Add-ons layer onto an existing project without replacing its files. Run `nix flake init -t github:ebaker/nix-devenv-templates#<add-on>` from the project root, then follow the add-on's guide to import its devenv module.

| Add-on | Adds |
|---|---|
| [`secrets-sops-addon`](templates/secrets-sops-addon/SECRETS-SOPS.md) | SOPS and age encryption for application secrets |
| [`typescript-playwright-addon`](templates/typescript-playwright-addon/TYPESCRIPT-PLAYWRIGHT.md) | Playwright Test and browser automation in `.typescript-playwright/` |
| [`python-playwright-addon`](templates/python-playwright-addon/PYTHON-PLAYWRIGHT.md) | Python Playwright tests and automation in `.python-playwright/` |
| [`shell-addon`](templates/shell-addon/SHELL.md) | ShellCheck and shfmt for shell scripts |

For a standalone browser automation project, start from `base` and add the Playwright add-on for your language.

## Using with coding agents

Each project's `AGENTS.md` tells an agent how to build, test and check it, and `make ci` gives it one command to verify its work. Add-on guides explain how to integrate them into a host project. A prompt that starts a project:

> Create a new project in an empty directory from `github:ebaker/nix-devenv-templates#python` with `nix flake init`. Keep the generated lockfiles. Replace the example code with a CLI that [what it should do], add behavior tests for it, update `AGENTS.md` and the README with the project's purpose, and run `make ci` until it passes.

For templates with `make bootstrap` or `make init`, ask the agent to run that first.

## Prerequisites

On Linux and WSL 2, follow [devenv's getting started guide](https://devenv.sh/getting-started/) to install Nix and devenv.

<details>
<summary>macOS</summary>

Install [Determinate Nix](https://docs.determinate.systems/getting-started/individuals/) with its macOS installer, which enables flakes and the `nix` command. Open a new terminal, then install devenv:

```sh
nix profile install nixpkgs#devenv
devenv --version
```

[direnv](https://direnv.net) is optional; it enters the environment when you `cd` into a project. To install it and enable it for zsh:

```sh
brew install direnv   # or: nix profile install nixpkgs#direnv
echo 'eval "$(direnv hook zsh)"' >> ~/.zshrc
```

Restart the terminal after adding the hook.

</details>

`make` targets enter devenv automatically when it is installed. For an interactive shell, run `devenv shell`, or `direnv allow` once per project.

## Without Nix

Creating a project needs Nix (`nix flake init`). After that, collaborators and CI jobs without Nix can clone it, install the tools listed in its README's "Without devenv" section, and run `make ci`: the Makefile runs tools from `PATH` when devenv is not installed. Version files such as `.python-version`, `.nvmrc` and `rust-toolchain.toml` match `devenv.nix`, so version managers and CI setup actions pick them up. Git hooks come from devenv, so without it `make ci` is the check to run before pushing.

This covers every template except `nix`, which packages software with Nix and needs it by design.

## Platforms

| Platform | Tested in CI |
|---|---|
| Linux x86_64 | All templates and add-ons, including the Docker-backed tests; templates also without Nix |
| macOS on Apple Silicon | Every template except `compose`, with devenv, and the shell add-on; no Docker-backed or without-Nix tests, and the secrets and Playwright add-ons are not run |
| Linux aarch64 | Declared in the templates, not run in CI |
| WSL 2 | Works as Linux, not run in CI |

## After you generate a project

- Commit the lockfiles it creates: `devenv.lock`, the language lockfile (`uv.lock`, `pnpm-lock.yaml`, `Cargo.lock`, ...) and, for `nix`, `flake.lock`.
- Replace the example code, and update `AGENTS.md` and the README with the project's purpose.
- A template is a one-time copy: later improvements here do not reach existing projects. Compare against this repository's history when you want them.

## Development

| Command | Purpose |
|---|---|
| `make lint` | Nix formatting and static analysis, workflow syntax, ShellCheck, template registration and version agreement |
| `make check` | Evaluate every template and add-on without building packages |
| `make init-test` | Initialize each template with `nix flake init` and check its files |
| `make test T=<name>` | Run one template's workflow in a disposable project |
| `make test-all` | Run every template and add-on workflow |
| `make hooks` | Install the commit-msg hook that checks Conventional Commits |
| `make commit-check` | Check commit messages, by default those not yet on `origin/main` |

Docker-backed tests can be skipped with `SKIP_DOCKER=1`; the optional NixOS VM test runs with `RUN_NIXOS_VM=1 make test T=nix`. Conventions, and the steps for adding a template, are in [AGENTS.md](AGENTS.md).

## License

[0BSD](LICENSE). Projects you generate from these templates are yours, with no attribution required.
