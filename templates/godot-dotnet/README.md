# Godot (C#)

A Godot 4.8 Mono project on .NET 10, managed by [devenv](https://devenv.sh). It targets Linux and Apple Silicon macOS; on Windows use WSL2.

## Quickstart

```sh
direnv allow   # or: devenv shell
make           # lists the targets
```

First run creates `devenv.lock`; commit it so everyone gets the same versions. Without direnv or make, `devenv shell` works the same. Use `sh scripts/dotnet.sh <command>` for direct .NET commands; when Docker Desktop exposes its WSL bind mounts, the wrapper gives Godot-related processes a smaller mount namespace.

## Without Nix

Everything runs without Nix or devenv when the tools are on your `PATH`: `make` only wraps commands in `devenv shell --` if devenv is installed.

Install the .NET 10 SDK and Godot 4.8 Mono (set `GODOT_BIN` if it is not `godot` on your `PATH`) plus the matching export templates from the Godot editor. On Linux, make sure `fontconfig` is available. On WSL with Docker Desktop integration enabled, install Bubblewrap too; the Nix shell already provides it. `make test` also requires GNU `timeout` (`timeout` on Linux or `gtimeout` on macOS) so the headless runtime check cannot hang indefinitely. `make import`, `make build`, `make lint`, `make test` and `make export` then work; they call `scripts/*.sh`.

## Included

| | |
|---|---|
| Godot 4.8 Mono | the nixpkgs build and its matching export templates |
| Export templates | from nixpkgs, linked where Godot looks. Presets: Windows Desktop, Linux, macOS |
| `dotnet format` | `make lint`, `make fmt` for C# |

Common targets: `make import` (assets, needed on a fresh checkout), `make build`, `make lint`, `make test`, `make test-runtime`, `make export PRESET="Windows Desktop" OUT=build/Game.exe`, `make editor`. On Linux, `godot-xvfb` runs Godot with a virtual display.

`make ci` runs the format check, build, asset import and tests. The development shell includes `xdg-user-dirs`, which Godot calls through `xdg-user-dir` during headless import.

## Tests

The template includes a small [2dog](https://2dog.dev/) xUnit host in `Game.xunit/`. It references `Game.csproj`, uses the embedded Godot 4.8 engine, and checks that the configured main scene loads and joins the scene tree.

It also includes `tests/runtime_smoke.gd`, a headless Godot smoke test that instantiates the configured main scene and checks that it becomes ready. The runner requires its PASS marker and rejects Godot `ERROR:` output, because the engine may not return a reliable exit code for runtime errors. `make test` runs both test suites, and `make ci` includes them both. Run only the runtime check with:

```sh
make test-runtime
```

The runtime smoke test is a starter scaffold, not gameplay coverage. Extend it with deterministic player actions and observable outcomes as the project gains gameplay. Use interactive playtesting for presentation, audio, and pacing changes that headless checks cannot judge.

The 2dog xUnit host starts Godot for tests, so tests can load scenes and use Godot objects without starting the editor. Keep test code in `Game.xunit/`; its `.gdignore` prevents the editor from treating the .NET host as game content. Put scene fixtures used only by tests in the root `test_scenes/` directory, which stays visible to Godot.

2dog's runtime packages are pinned in `Directory.Build.props` to `4.8.0.241`; xUnit is pinned in `Game.xunit/Game.xunit.csproj` and the test runner is selected by `global.json`. Both projects include NuGet lockfiles. Keep `Godot.NET.Sdk`, 2dog's version and the lockfiles aligned when upgrading.

Without Nix, install the .NET 10 SDK, Godot 4.8 Mono, and its matching export templates. On WSL, also install Bubblewrap. `make test` runs the xUnit host through `scripts/dotnet.sh`; direct .NET commands on WSL should use that script too:

```sh
sh scripts/dotnet.sh test --project Game.xunit
```

## Notes

- Keep `Godot.NET.Sdk` in `Game.csproj` equal to the Godot version in the shell, and keep `Game.slnx` next to the `.csproj` (exports need it).
- macOS exports need `rendering/textures/vram_compression/import_etc2_astc=true` (set in `project.godot`) and ad-hoc signing (`codesign/codesign=1`); they are ad-hoc signed but not notarized.
- Under WSL the shell forces software rendering because GPU pass-through crashed Godot in the tested environment. When Docker Desktop exposes its WSL bind mounts, the Bubblewrap wrapper creates a smaller mount namespace for Godot-related processes and read-only binds `/run/opengl-driver` when present, so WSLg can create GL contexts. It leaves the host mount namespace unchanged and does not isolate network access. Godot may segfault on shutdown, so `sh scripts/godot-export.sh` judges success by the output file and `ERROR:` lines, not the exit code.
- On Apple Silicon the first `devenv shell` may compile Godot if it is not in the binary cache.

## Layout

- `project.godot`, `Main.tscn`, `Main.cs`, `Game.csproj`, `Game.slnx`, `export_presets.cfg`: the placeholder project
- `Game.xunit/`: the 2dog xUnit test host
- `scripts/`: Godot and .NET wrappers plus import/export helpers used by `make`
- `devenv.nix`: toolchain, export-template link, and `godot` / `godot-xvfb` shell commands

Root-level `test_scenes/` is available for scene fixtures; `.gitignore` excludes generated .NET and Godot outputs.

## Make it yours

Replace the hello-world code, edit `AGENTS.md` (project description and conventions for AI agents), and delete this section. Git hooks (devenv `git-hooks`) format and lint on commit once you have entered the shell in a git repo; `.github/workflows/ci.yml` runs `make ci`.
