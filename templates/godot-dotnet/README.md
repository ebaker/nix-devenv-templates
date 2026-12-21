# Godot (C#)

A Godot 4.8 Mono project on .NET 10, managed by [devenv](https://devenv.sh). It targets Linux and Apple Silicon macOS; on Windows use WSL2.

## Quickstart

```sh
direnv allow   # or: devenv shell
make           # lists the targets
```

First run creates `devenv.lock`; commit it so everyone gets the same versions. Without direnv or make, `devenv shell` and the underlying commands work the same.

## Without Nix

Everything runs without Nix or devenv when the tools are on your `PATH`: `make` only wraps commands in `devenv shell --` if devenv is installed.

Install the .NET 10 SDK and Godot 4.8 Mono (set `GODOT_BIN` if it is not `godot` on your `PATH`) plus the matching export templates from the Godot editor. `make import`, `make build`, `make lint` and `make export` then work; they call `scripts/*.sh`, which need nothing from Nix.

## Included

| | |
|---|---|
| Godot 4.8 Mono | the nixpkgs build; `godot` in the shell runs the unwrapped editor (`$GODOT_BIN`) with the .NET 10 SDK, because nixpkgs' wrapper puts .NET 8 first on `PATH` |
| Export templates | from nixpkgs, linked where Godot looks. Presets: Windows Desktop, Linux, macOS |
| `dotnet format` | `make lint`, `make fmt` for C# |

Common targets: `make import` (assets, needed on a fresh checkout), `make build`, `make export PRESET="Windows Desktop" OUT=build/Game.exe`, `make editor`. On Linux, `godot-xvfb` runs Godot with a virtual display.

`make ci` runs the format check, build and asset import. The development shell includes `xdg-user-dirs`, which Godot calls through `xdg-user-dir` during headless import.

## Notes

- Keep `Godot.NET.Sdk` in `Game.csproj` equal to the Godot version in the shell, and keep `Game.sln` next to the `.csproj` (exports need it).
- macOS exports need `rendering/textures/vram_compression/import_etc2_astc=true` (set in `project.godot`) and ad-hoc signing (`codesign/codesign=1`); they are unsigned and not notarized.
- Under WSL the shell forces software rendering, because the GPU pass-through can crash Godot. Godot may segfault on shutdown, so `sh scripts/godot-export.sh` judges success by the output file and `ERROR:` lines, not the exit code.
- On Apple Silicon the first `devenv shell` may compile Godot if it is not in the binary cache.

## Layout

- `project.godot`, `Main.tscn`, `Main.cs`, `Game.csproj`, `Game.sln`, `export_presets.cfg`: the placeholder project
- `scripts/`: `godot.sh`, `godot-import.sh`, `godot-export.sh`, used by `make` and runnable on their own
- `devenv.nix`: toolchain, export-template link, and `godot` / `godot-xvfb` shell commands

## Make it yours

Replace the hello-world code, edit `AGENTS.md` (project description and conventions for AI agents), and delete this section. Git hooks (devenv `git-hooks`) format and lint on commit once you have entered the shell in a git repo; `.github/workflows/ci.yml` runs `make ci`.
