# Godot with C#

A Godot 4.8 Mono project using .NET 10, [2dog](https://2dog.dev/) xUnit tests, and Windows, Linux, and macOS export presets. The toolchain is provided by [devenv](https://devenv.sh). The project is intended for Linux and Apple Silicon macOS; on Windows, use WSL 2.

## Start

```sh
git init
nix flake init -t github:ebaker/nix-devenv-templates#godot-dotnet
direnv allow   # or: devenv shell
make ci
```

Commit the generated `devenv.lock` and both `packages.lock.json` files. `make ci` formats and builds the C# projects, imports Godot assets, and runs the xUnit and headless runtime tests.

## Commands and tests

- `make godot-import` imports assets after a fresh checkout; `make build` builds the game.
- `make test` runs xUnit tests and the headless runtime smoke test; `make test-runtime` runs only the latter.
- `make lint` verifies C# formatting; `make format` applies it.
- `make godot-export PRESET="Windows Desktop" OUT=build/Game.exe` exports a build. Presets are `Windows Desktop`, `Linux`, and `macOS`.
- `make godot-editor` opens the Godot editor; `make clean` removes generated output.

Headless import, export and the runtime smoke test stop after 600 seconds, because a failed .NET load can hang silently; set `GODOT_TIMEOUT` (seconds) to change that. The editor and other interactive runs have no time limit unless you set `GODOT_TIMEOUT`.

Exporting restores `packages.lock.json` for the export's runtime identifier. `make godot-export` puts the committed lockfile back afterwards; if you export from the editor instead, run `git checkout packages.lock.json` before committing.

The 2dog tests live in `Game.xunit/`. Put scene fixtures used by those tests in the root `test_scenes/` directory so Godot can load them. The headless smoke test is `tests/runtime_smoke.gd`; it checks that the main scene loads and becomes ready. That is startup coverage, not gameplay coverage. When adding gameplay, test deterministic actions and observable results. Use interactive playtesting for visuals, audio, and pacing.

Run direct .NET commands through `sh scripts/dotnet.sh`; this keeps the WSL mount handling active. On WSL with Docker Desktop mounts, the wrapper uses Bubblewrap to limit the mount namespace visible to Godot-related processes and exposes `/run/opengl-driver` read-only when present. The development shell selects software rendering on WSL. On other systems the wrapper runs commands directly.

## Without devenv

Collaborators and CI jobs without Nix install the tools themselves; Make then runs them from `PATH` on Linux and macOS, and `make ci` is the same entry point.

- The .NET 10 SDK: `global.json` pins it (10.0.100 or a later feature band). Use Microsoft's installer or `dotnet-install` script, or your package manager.
- Godot 4.8 Mono (the .NET build). Set `GODOT_BIN` if the executable is not named `godot`, for example `export GODOT_BIN=godot-mono`. Export templates for 4.8 Mono are only needed for `make godot-export`, not for `make ci`.
- GNU `timeout` (`gtimeout` on macOS, from coreutils).
- Linux: `fontconfig` and `xdg-user-dirs`, from the distribution's packages.

```sh
make ci
```

Git hooks come from devenv, so without it there are none: run `make ci` before pushing. The versions are set in `devenv.nix` (`dotnet-sdk_10`, `godot_4_8-mono`) and `global.json`; change them together.

WSL with Docker Desktop bind mounts is the exception: there the wrappers run Godot and .NET in a Bubblewrap sandbox that exposes only `/nix/store`, so they need the Nix/devenv toolchain and stop with an error otherwise.

## Project notes

Keep `Godot.NET.Sdk` in `Game.csproj`, the Godot version in `devenv.nix`, and the 2dog versions in `Directory.Build.props` aligned. Update both NuGet lockfiles when package references change. Exports use ad-hoc signing on macOS and are not notarized. The macOS preset requires the texture setting already enabled in `project.godot`.

Godot may report an error or crash during shutdown under software rendering. The import, export and runtime wrappers check the expected artifact or success marker and reject Godot `ERROR:` output instead of relying only on the process exit code. Apple Silicon macOS is declared in `devenv.nix` but not tested in this repository's CI, and nixpkgs' Godot may build from source there on first shell entry if no binary cache entry is available. `devenv.yaml` uses `nixpkgs-unstable` because `devenv-nixpkgs/rolling` does not yet provide `godot_4_8-mono`.

After replacing the starter scene, update `AGENTS.md` with the game's purpose, test locations, and project-specific conventions. Keep tests bounded and deterministic, and run `make ci` before reporting a change as verified.
