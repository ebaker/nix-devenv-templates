# AGENTS.md

Instructions for AI coding agents (Claude Code, opencode, Codex, ...). `CLAUDE.md` just points here, so keep one copy.

## What this project is

<!-- One or two sentences: what the game is. -->

A Godot C# project (the .NET build of Godot). Versions: Godot in `devenv.nix`, `project.godot` (`config/features`) and `Game.csproj` (`Godot.NET.Sdk`); the .NET SDK in `devenv.nix` and `global.json`.

## Environment

- [devenv](https://devenv.sh) provides the toolchain (recommended): run `devenv shell` or let direnv load it. Without Nix, install the tools listed in README "Without devenv". Change tool versions in `devenv.nix` and `global.json` (.NET SDK) together.
- Install what the project needs inside the project, never system- or user-wide: add command-line tools to `packages` in `devenv.nix` and libraries to the project's dependency file, not with `brew install`, `apt`, `npm install -g`, `pip install --user` or `cargo install`.
- `make` lists the targets. Run direct Godot and .NET commands through the scripts in `scripts/`; on WSL with Docker Desktop bind mounts, they apply the process-local mount fix.

## Commands

- Build: `make build`
- Tests: `make test` (2dog xUnit host plus a headless Godot runtime smoke test)
- Runtime smoke test only: `make test-runtime`
- Import assets (fresh checkout): `make godot-import`
- Lint / format C#: `make lint` / `make format` (`dotnet format`)
- Export: `make godot-export PRESET="Windows Desktop" OUT=build/Game.exe` (presets: Windows Desktop, Linux, macOS)
- CI: `make ci` (format check, build, import, tests); clean: `make clean`
- Run headless: `godot --headless --path . --quit-after 60`; with a virtual display on Linux: `godot-xvfb`

## Conventions

- Commit messages follow Conventional Commits (`feat:`, `fix:`, `docs:`, `test:`, `chore:`, ...). devenv's commit-msg hook checks each one; `make commit-check` checks a range, and CI runs it on pushed commits.
- Open the editor with `make godot-editor`. In the dev shell, run Godot through the `godot` command, which uses the nixpkgs editor and .NET SDK. Without devenv, install the Godot and .NET versions from README "Without devenv" and set `GODOT_BIN` if the executable is not named `godot`.
- Imports and exports are judged by `ERROR:` lines (and, for exports, the output file), not Godot's exit code (it can crash on shutdown under software rendering). The import also requires every `dest_files` entry in the `.import` files to exist, and ignores one known Godot shutdown error (`Parameter "singleton" is null` at `is_cmdline_mode`, godotengine/godot#126531) that it logs after a fresh build (seen on macOS and on GitHub's Linux runners), once the import is done.
- Headless import, export and the runtime smoke test are bounded by `GODOT_TIMEOUT` (default 600 seconds). The editor and other interactive `scripts/godot.sh` runs are unbounded unless `GODOT_TIMEOUT` is set.
- Exporting rewrites `packages.lock.json` for the export runtime identifier; `make godot-export` restores the committed file afterwards. After an export from the editor, run `git checkout packages.lock.json` before committing.
- `xdg-user-dirs` is included because Godot invokes `xdg-user-dir` during headless project import. Keep it available in the development shell.
- Keep C# test code in `Game.xunit/`; `Game.csproj` excludes it and `Game.xunit/.gdignore` keeps Godot from importing the .NET test host. The host references `Game.csproj` and tests Godot APIs through 2dog's embedded Godot engine. Put `.tscn` fixtures in the root `test_scenes/` directory; keep it visible to Godot.
- When changing meaningful runtime behavior, add or extend a test at the level where it can fail. Prefer checking a real action and its outcome over checking only that a node or resource exists. Use `tests/runtime_smoke.gd` for a short headless scene flow and `Game.xunit/` for isolated logic or Godot API tests.
- Keep runtime tests deterministic and bounded. Use controlled setup where possible, avoid long waits and random outcomes, and give failures clear messages. The starter runtime smoke test only checks that the configured main scene loads and becomes ready; extend it when the project gains real gameplay, and do not treat startup coverage as gameplay coverage.
- The runtime runner requires the `RUNTIME_SMOKE_PASS:` marker and fails if Godot prints `ERROR:`. Preserve those signals when changing the smoke test or runner; Godot's process exit code alone is not a reliable result.
- Headless tests do not verify presentation, audio, or pacing. For changes in those areas, run the game interactively and report what was checked.
- Run .NET commands through `make` or `sh scripts/dotnet.sh`. When Docker Desktop's WSL bind mounts are present, that wrapper uses Bubblewrap to give Godot-related processes a small mount namespace while keeping the project, Nix store and NuGet package cache available. It also exposes `/run/opengl-driver` read-only when present. It does not isolate network access. The sandbox exposes only `/nix/store`, so on WSL with Docker Desktop mounts the Nix/devenv toolchain is required. On other systems (Linux, macOS) it runs the command directly, with or without Nix.
- Keep `Godot.NET.Sdk` in `Game.csproj` and the `TwoDog*` versions in `Directory.Build.props` aligned with the Godot version in `devenv.nix` and `project.godot`. The xUnit host uses Microsoft.Testing.Platform, selected by `global.json`.
- Commit both projects' `packages.lock.json` files and update them together with package references.
- Match the surrounding code: naming, comment density, idiom. Prefer small, reviewable changes.
- Run `make ci` before saying something works. Git hooks come from devenv `git-hooks` and format and lint on commit; without devenv there are none, so run `make ci` before pushing.
- `devenv.nix` sets `git-hooks.package = pkgs.pre-commit` on purpose: this project's nixpkgs has a prek that registers hooks only in Git config, which older system gits (such as Apple's) ignore, so commits made outside the shell would skip the hooks. Keep it until the comment there says otherwise.

## Boundaries

- Never commit secrets. Keep keys in `.env` (gitignored). Do not read or print `.env`.
- Ask before: deleting files you did not create, rewriting git history, pushing, or adding dependencies.
- Report failures with the real output. Do not claim success for steps you skipped.
