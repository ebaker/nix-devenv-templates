# nix-devenv-templates

[devenv](https://devenv.sh) project templates, usable with `nix flake init`.

| Template | Contents |
|---|---|
| `python` | Python 3.12, venv, pip + uv, ruff (lint, format, sorted imports), ty (types), pytest |
| `godot-dotnet` | Godot 4.7 Mono + .NET 10 starter project with Windows, Linux and macOS export presets (Linux, Apple Silicon) |
| `typescript` | Node 22, pnpm, TypeScript 7, Biome (lint, format, sorted imports), `node --test` |
| `rust` | Rust toolchain from nixpkgs, clippy, rustfmt, rust-analyzer |

## Use

```sh
nix flake init -t github:ebaker/nix-devenv-templates#python
direnv allow   # or: devenv shell
```

Requires [Nix](https://nixos.org) (flakes enabled), [devenv](https://devenv.sh/getting-started/) and optionally direnv. Works on Linux and macOS; on Windows use WSL2. After the first `devenv shell`, commit the generated `devenv.lock` in your project so toolchain versions stay pinned.
Local path works too: `nix flake init -t ~/r/nix-devenv-templates#python`.

## Make targets

The Makefile is optional: it only calls each ecosystem's own commands (`package.json` scripts for TypeScript, cargo aliases in `.cargo/config.toml` for Rust, the tools directly for Python and Godot), so `pnpm run typecheck` and `cargo lint` work without it. Every language template ships a hello-world project with a test, a `ci` workflow for GitHub Actions (`make ci` in the dev shell), git hooks that format and lint on commit (devenv `git-hooks`, installed when you enter the shell inside a git repo), an `AGENTS.md` (with that template's commands), `.gitignore` (OS, editors, ecosystem), `.editorconfig` and a `Makefile`: `make` lists the targets (`test`, `lint`, `fmt`, `ci`, `clean`, ...). They work with or without direnv, because outside the dev shell each command is run through `devenv shell --`. In this repo: `make check` evaluates every template, `make test T=python` runs a template's real workflow (format, lint, build, test, and for Godot three exports), `make init-test` checks `nix flake init`, `make lint` runs nixfmt, statix, deadnix and actionlint, and `make fmt` formats the Nix files.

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
