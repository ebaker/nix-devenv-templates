# AGENTS.md

Instructions for AI coding agents (Claude Code, opencode, Codex, ...). `CLAUDE.md` just points here, so keep one copy.

## What this project is

<!-- One or two sentences: what the game is. -->

A Godot 4.8 C# (.NET 10) project.

## Environment

- The toolchain comes from Nix + [devenv](https://devenv.sh): run `devenv shell` (or let direnv load it). Do not install global tools or change the toolchain outside `devenv.nix`.
- `make` lists the targets. They call the ecosystem's own commands, so the underlying commands work without make.

## Commands

- Build: `make build`
- Import assets (fresh checkout): `make import`
- Lint / format C#: `make lint` / `make fmt` (`dotnet format`)
- Export: `make export PRESET="Windows Desktop" OUT=build/Game.exe` (presets: Windows Desktop, Linux, macOS)
- CI: `make ci` (format check, build, import); clean: `make clean`
- Run headless: `godot --headless --path . --quit-after 60`; with a virtual display on Linux: `godot-xvfb`

## Conventions

- Run Godot through the `godot` command in the dev shell, not a system install: it uses the unwrapped nixpkgs editor and the .NET 10 SDK.
- Exports are judged by output files and `ERROR:` lines, not Godot's exit code (it can crash on shutdown under software rendering).
- `xdg-user-dirs` is included because Godot invokes `xdg-user-dir` during headless project import. Keep it available in the development shell.
- Keep `Godot.NET.Sdk` in `Game.csproj` equal to the Godot version in the dev shell.
- Match the surrounding code: naming, comment density, idiom. Prefer small, reviewable changes.
- Run `make ci` before saying something works. Git hooks (devenv `git-hooks`) format and lint on commit.

## Boundaries

- Never commit secrets. Keep keys in `.env` (gitignored). Do not read or print `.env`.
- Ask before: deleting files you did not create, rewriting git history, pushing, or adding dependencies.
- Report failures with the real output. Do not claim success for steps you skipped.
