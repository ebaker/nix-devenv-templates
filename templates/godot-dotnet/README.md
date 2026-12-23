# Godot with C# project

A Godot (.NET build) game in C#, with [2dog](https://2dog.dev/) xUnit tests, a headless runtime smoke test, and Windows, Linux and macOS export presets. The toolchain is provided by [devenv](https://devenv.sh). The project is intended for Linux and Apple Silicon macOS; on Windows, use WSL 2.

Created from the [`godot-dotnet` template](https://github.com/ebaker/nix-devenv-templates/tree/main/templates/godot-dotnet) in nix-devenv-templates.

## Set up from the template

> [!NOTE]
> One-time steps for whoever creates the project. Delete this section afterwards.

```sh
mkdir my-game && cd my-game
git init
nix flake init -t github:ebaker/nix-devenv-templates#godot-dotnet
make ci
```

1. Commit the template files, including both `packages.lock.json` files, together with the generated `devenv.lock`. Commit messages follow [Conventional Commits](https://www.conventionalcommits.org), for example `git commit -m "chore: initialize project from template"`.
2. Replace the starter scene (`Main.tscn`, `Main.cs`) and its tests, and the title and description above with your project's.
3. Update `AGENTS.md` with the game's purpose, test locations and project-specific conventions.

## Requirements

[Nix and devenv](https://devenv.sh/getting-started/), and optionally [direnv](https://direnv.net). To work without Nix, see [Without devenv](#without-devenv).

## Get started

```sh
direnv allow   # or: devenv shell
make ci
```

`make ci` checks C# formatting, builds the projects, imports Godot assets (as `make godot-import` does after a fresh checkout), and runs the xUnit and headless runtime tests. `make` targets enter devenv on their own when it is installed.

## Commands

- `make godot-import` imports assets after a fresh checkout; `make build` builds the game.
- `make test` runs xUnit tests and the headless runtime smoke test; `make test-runtime` runs only the latter.
- `make lint` verifies C# formatting; `make format` applies it.
- `make godot-export PRESET="Windows Desktop" OUT=build/Game.exe` exports a build. Presets are `Windows Desktop`, `Linux` and `macOS`.
- `make godot-editor` opens the Godot editor; `make clean` removes generated output.
- Run other .NET commands through `sh scripts/dotnet.sh`, which keeps the WSL mount handling active.
- `make commit-check` checks that commit messages follow [Conventional Commits](https://www.conventionalcommits.org): by default the commits not yet on `origin/main`, or `RANGE=<rev-range>`. devenv's commit-msg hook checks each message as you commit, and CI checks the pushed commits.

Headless import, export and the runtime smoke test stop after 600 seconds, because a failed .NET load can hang silently; set `GODOT_TIMEOUT` (seconds) to change that. The editor and other interactive runs have no time limit unless you set `GODOT_TIMEOUT`.

## Project layout

- `project.godot`, `Main.tscn`, `Main.cs`: the Godot project and its starter scene.
- `Game.csproj`, `Game.slnx`, `Directory.Build.props`: the C# project and shared build settings, including the 2dog versions.
- `Game.xunit/`: the 2dog xUnit tests.
- `test_scenes/`: scene fixtures used by those tests, in the root so Godot can load them.
- `tests/runtime_smoke.gd`: the headless smoke test.
- `scripts/`: wrappers for Godot and .NET that handle timeouts, WSL mounts and output checks.
- `export_presets.cfg`: the Windows, Linux and macOS export presets.
- `global.json`, `devenv.nix`, `devenv.yaml`: the .NET SDK version, the development environment and git hooks.

## Testing

The 2dog tests live in `Game.xunit/`; put the scene fixtures they load in `test_scenes/`. The headless smoke test checks that the main scene loads and becomes ready. That is startup coverage, not gameplay coverage. When adding gameplay, test deterministic actions and observable results, and use interactive playtesting for visuals, audio and pacing. Keep tests bounded and deterministic.

## Without devenv

Collaborators and CI jobs without Nix install the tools themselves; Make then runs them from `PATH` on Linux and macOS, and `make ci` is the same entry point.

- The .NET SDK that `global.json` names (that feature band or a later one). Use Microsoft's installer or `dotnet-install` script, or your package manager. If .NET is not in a standard location (for example after `dotnet-install`), set `DOTNET_ROOT` to its directory so Godot can load it.
- Godot, .NET build, of the version in `project.godot` (`config/features`). Set `GODOT_BIN` if the executable is not named `godot`, for example `export GODOT_BIN=godot-mono`. Export templates for that version are only needed for `make godot-export`, not for `make ci`.
- GNU `timeout` (`gtimeout` on macOS, from coreutils).
- Linux: `fontconfig`, ICU (`libicu`) and `xdg-user-dirs`, from the distribution's packages.

```sh
make ci
```

Git hooks come from devenv, so without it there are none: run `make ci` before pushing.

WSL with Docker Desktop bind mounts is the exception: there the wrappers run Godot and .NET in a Bubblewrap sandbox that exposes only `/nix/store`, so they need the Nix/devenv toolchain and stop with an error otherwise.

Optional: [convco](https://github.com/convco/convco) for `make commit-check` (`cargo install convco`, Homebrew's `convco`, or a release binary). Without devenv there is no commit-msg hook, so CI's check is what enforces commit messages.

## Keeping versions aligned

The Godot version appears in `devenv.nix` (the `godot_*-mono` package), `project.godot` (`config/features`) and `Game.csproj` (`Godot.NET.Sdk`); the 2dog versions are in `Directory.Build.props`; the .NET SDK is in `devenv.nix` and `global.json`. Change each set together, and update both NuGet lockfiles when package references change.

## Known issues

- Exporting restores `packages.lock.json` for the export's runtime identifier. `make godot-export` puts the committed lockfile back afterwards; if you export from the editor instead, run `git checkout packages.lock.json` before committing.
- Godot may report an error or crash during shutdown under software rendering, which the development shell selects on WSL. The import, export and runtime wrappers check the expected artifact or success marker and reject Godot `ERROR:` output instead of relying only on the exit code.
- On WSL with Docker Desktop mounts, the wrappers use Bubblewrap to limit the mount namespace visible to Godot-related processes, and expose `/run/opengl-driver` read-only when present. On other systems they run commands directly.
- Godot can crash on exit after an import that follows a fresh build, seen on macOS and with the same error on GitHub's Linux runners ([godotengine/godot#126531](https://github.com/godotengine/godot/pull/126531)). `make godot-import` ignores that one shutdown error, and only once every imported file listed in the `.import` files is present; the runtime smoke test then loads the imported project icon.
- macOS exports use ad-hoc signing and are not notarized. The macOS preset requires the texture setting already enabled in `project.godot`.
- `devenv.yaml` uses `nixpkgs-unstable`, because `devenv-nixpkgs/rolling` does not provide the Godot .NET package this project uses.
