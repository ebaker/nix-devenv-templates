# nix-devenv-templates

Starter projects with a reproducible toolchain, for the stacks I actually use: Python, TypeScript, Rust and Godot (C#).

![nextjs canary](https://github.com/ebaker/nix-devenv-templates/actions/workflows/nextjs-canary.yml/badge.svg)
![typescript-vite canary](https://github.com/ebaker/nix-devenv-templates/actions/workflows/typescript-vite-canary.yml/badge.svg)

The badge is a weekly check that the `nextjs` template still bootstraps against the latest `create-next-app` and runs. If it is red, a Next.js change needs a fix in `templates/nextjs`; it can also be run by hand from the Actions tab.
The Vite badge checks that the `typescript-vite` template bootstraps against the latest `create-vite` and runs. A failure means its bootstrap patches may need an update.

## Why this exists

I kept rebuilding the same [devenv](https://devenv.sh) setup for every new project. Each template here is a working hello-world with the toolchain pinned through Nix, so it behaves the same on a Mac and on Linux, and with formatting, linting, tests, git hooks and CI wired up from the first commit. It also ships an `AGENTS.md` with the project's real commands, so an AI coding agent knows how to build and test it without guessing.

| Template | Contents |
|---|---|
| `base` | No language: git hooks, CI, `.editorconfig`, `AGENTS.md`; add your own language |
| `python` | Python 3.12, venv, pip + uv, ruff (lint, format, sorted imports), ty (types), pytest |
| `godot-dotnet` | Godot 4.7 Mono + .NET 10 starter project with Windows, Linux and macOS export presets (Linux, Apple Silicon) |
| `typescript` | Node 22, pnpm, TypeScript 7, Biome (lint, format, sorted imports), `node --test` |
| `typescript-vite` | React + TypeScript + Vite, scaffolded with current `create-vite`, Biome and Vitest |
| `nextjs` | Next.js + Postgres with Docker Compose (runs without Nix), Biome, tests, smoke test. Scaffolded by `make bootstrap` with the current `create-next-app`, so it never goes stale |
| `rust` | Rust toolchain from nixpkgs, clippy, rustfmt, rust-analyzer |

## Use

`nix flake init -t github:ebaker/nix-devenv-templates` on its own prints the list of templates.

```sh
nix flake init -t github:ebaker/nix-devenv-templates#python
direnv allow   # or: devenv shell
```

Requires [Nix](https://nixos.org) (flakes enabled), [devenv](https://devenv.sh/getting-started/) and optionally direnv. Works on Linux and macOS; on Windows use WSL2. After the first `devenv shell`, commit the generated `devenv.lock` in your project so toolchain versions stay pinned.
Local path works too: `nix flake init -t ~/r/nix-devenv-templates#python`.

## Start a new project

Copy this into a prompt (or follow it by hand). It works for a person or an AI agent.

```text
Start a new project from github:ebaker/nix-devenv-templates.
1. In a new, empty directory, run `git init`, then
   nix flake init -t github:ebaker/nix-devenv-templates#<python|typescript|typescript-vite|rust|godot-dotnet>
2. Run `direnv allow` (or `devenv shell`). This creates devenv.lock; commit it.
3. Replace the hello-world code, and edit AGENTS.md: describe the project and its conventions.
4. `make ci` must pass before every commit. Git hooks format and lint on commit.
5. Install nothing outside devenv.nix; change toolchain versions there.
```

## Make targets

The Makefile is optional: it only calls each ecosystem's own commands (`package.json` scripts for TypeScript, cargo aliases in `.cargo/config.toml` for Rust, the tools directly for Python and Godot), so `pnpm run typecheck` and `cargo lint` work without it. Every language template ships a hello-world project with a test, a `ci` workflow for GitHub Actions (`make ci` in the dev shell), git hooks that format and lint on commit (devenv `git-hooks`, installed when you enter the shell inside a git repo), an `AGENTS.md` (with that template's commands), `.gitignore` (OS, editors, ecosystem), `.editorconfig` and a `Makefile`: `make` lists the targets (`test`, `lint`, `fmt`, `ci`, `clean`, ...). They work with or without direnv, because outside the dev shell each command is run through `devenv shell --`. The `nextjs` and `typescript-vite` templates scaffold their app from the current upstream starter during `make bootstrap`. In this repo: `make check` evaluates every template, `make test T=python` runs a template's real workflow (format, lint, build, test, and for Godot three exports), `make init-test` checks `nix flake init`, `make lint` runs nixfmt, statix, deadnix and actionlint, and `make fmt` formats the Nix files.

## AI agents

Each language template ships an `AGENTS.md` with that template's commands, and a `CLAUDE.md` that just points to it (`@AGENTS.md`); opencode and Codex read `AGENTS.md` directly. Personal, cross-project settings (providers, API keys, global instructions) belong in your home directory, not in a project.

## Godot notes

- Commands: `godot`, `godot-import`, `godot-export "<preset>" <out>`, and on Linux `godot-xvfb`. Exports use the export templates from nixpkgs. Windows, Linux and macOS exports are tested from macOS and in CI on Linux. `godot-xvfb` is untested.
- The starter is a minimal project (`Game.csproj`, `Game.sln`, `export_presets.cfg`). Exports need the `.sln` next to the `.csproj`, `net10.0`, and `Godot.NET.Sdk` equal to the Godot version in the shell.
- nixpkgs' Godot wrapper puts a .NET 8 SDK first on `PATH`, so the template runs the unwrapped editor (`$GODOT_BIN`) with the .NET 10 SDK.
- macOS exports need `rendering/textures/vram_compression/import_etc2_astc=true` in `project.godot` (arm64/universal), and ad-hoc signing (`codesign/codesign=1`) so the app runs on Apple Silicon.
- Under WSL it forces software rendering, because the GPU pass-through can crash Godot.
- On Apple Silicon the first `devenv shell` may compile Godot if it is not in the binary cache.

## Add a template

Create `templates/<name>/` with `devenv.nix`, `devenv.yaml`, `.envrc`, `.gitignore` and a `Makefile`, register it in `flake.nix` (with a `welcomeText`), add it to the table above, list it in `TEMPLATES` and `tests/run.sh`, and in `tests/flake-init.sh`. `make lint check test init-test` must pass.
