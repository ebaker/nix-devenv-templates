# AGENTS.md

Instructions for AI coding agents (Claude Code, opencode, Codex, ...). `CLAUDE.md` just points here, so keep one copy.

## What this project is

<!-- One or two sentences: what the game is. -->

A Godot 4.7.2 C# (.NET 10) project.

## Environment

- The toolchain comes from Nix + [devenv](https://devenv.sh): run `devenv shell` (or let direnv load it). Do not install global tools or change the toolchain outside `devenv.nix`.
- `make` lists the targets. On WSL, run direct Godot and .NET commands through the scripts in `scripts/` so the process-local mount fix applies.

## Commands

- Build: `make build`
- Tests: `make test` (2dog xUnit host; runs against an embedded Godot engine)
- Import assets (fresh checkout): `make import`
- Lint / format C#: `make lint` / `make fmt` (`dotnet format`)
- Export: `make export PRESET="Windows Desktop" OUT=build/Game.exe` (presets: Windows Desktop, Linux, macOS)
- CI: `make ci` (format check, build, import, tests); clean: `make clean`
- Run headless: `godot --headless --path . --quit-after 60`; with a virtual display on Linux: `godot-xvfb`

## Conventions

- Run Godot through the `godot` command in the dev shell, not a system install: it uses the nixpkgs editor and .NET 10 SDK.
- Exports are judged by output files and `ERROR:` lines, not Godot's exit code (it can crash on shutdown under software rendering).
- `xdg-user-dirs` is included because Godot invokes `xdg-user-dir` during headless project import. Keep it available in the development shell.
- Keep C# test code in `Game.xunit/`; `Game.csproj` excludes it and `Game.xunit/.gdignore` keeps Godot from importing the .NET test host. The host references `Game.csproj` and tests Godot APIs through 2dog's embedded Godot 4.7.2 engine. Put `.tscn` fixtures in the root `test_scenes/` directory; keep it visible to Godot.
- Run .NET commands through `make` or `sh scripts/dotnet.sh`. On WSL, that wrapper uses Bubblewrap to hide Docker Desktop's large bind-mount list from Godot-related processes while keeping the project, Nix store and NuGet package cache available. It does not isolate network access. On other systems it runs the command directly.
- Keep `Godot.NET.Sdk` in `Game.csproj` and the `TwoDog*` versions in `Directory.Build.props` aligned at Godot 4.7.2. The xUnit host uses Microsoft.Testing.Platform, selected by `global.json`.
- Commit both projects' `packages.lock.json` files and update them together with package references.
- Match the surrounding code: naming, comment density, idiom. Prefer small, reviewable changes.
- Run `make ci` before saying something works. Git hooks (devenv `git-hooks`) format and lint on commit.
- On Git 2.54+ with prek 0.6.1+, devenv may print `git-hooks installer did not create every expected hook`: prek registers the hook in Git config, not as `.git/hooks/pre-commit`. Verify it with `git hook list --show-scope pre-commit` and `git hook run pre-commit`; do not disable the hooks based on that warning alone.

## Boundaries

- Never commit secrets. Keep keys in `.env` (gitignored). Do not read or print `.env`.
- Ask before: deleting files you did not create, rewriting git history, pushing, or adding dependencies.
- Report failures with the real output. Do not claim success for steps you skipped.
