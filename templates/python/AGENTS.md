# AGENTS.md

Instructions for AI coding agents (Claude Code, opencode, Codex, ...). `CLAUDE.md` just points here, so keep one copy.

## What this project is

<!-- One or two sentences: what it does and who it is for. -->

Python from Nix (version in `devenv.nix` and `.python-version`), with packages managed by uv (`pyproject.toml` + `uv.lock`) through devenv.

## Environment

- [devenv](https://devenv.sh) provides the toolchain (recommended): run `devenv shell` or let direnv load it. Without Nix, install the tools listed in README "Without devenv". Change tool versions in `devenv.nix` and `.python-version` together.
- Install what the project needs inside the project, never system- or user-wide: add command-line tools to `packages` in `devenv.nix` and libraries to the project's dependency file, not with `brew install`, `apt`, `npm install -g`, `pip install --user` or `cargo install`.
- `make` lists the targets. They call the ecosystem's own commands, so the underlying commands work without make.

## Commands

- Test: `make test` (pytest; `make test ARGS="-k name"` for one)
- Lint: `make lint` (ruff check + format check)
- Format: `make format` (ruff: fix, sort imports, format)
- Typecheck: `make typecheck` (ty)
- CI: `make ci` (lock check, lint, typecheck, test); clean: `make clean`
- Lock: `make lock` (`uv lock`) after editing dependencies by hand
- Run: `python hello.py`

## Conventions

- Commit messages follow Conventional Commits (`feat:`, `fix:`, `docs:`, `test:`, `chore:`, ...). devenv's commit-msg hook checks each one; `make commit-check` checks a range, and CI runs it on pushed commits.
- Add dependencies with `uv add <pkg>` (`uv add --dev <pkg>` for tools), and commit `pyproject.toml` and `uv.lock` together. The venv is synced on shell entry.
- Lint rules live in `pyproject.toml` (E, F, I, B, UP). Type-hint public functions.
- Match the surrounding code: naming, comment density, idiom. Prefer small, reviewable changes.
- Run `make ci` before saying something works. Git hooks come from devenv `git-hooks` and format and lint on commit; without devenv there are none, so run `make ci` before pushing.

## Boundaries

- Never commit secrets. Keep keys in `.env` (gitignored). Do not read or print `.env`.
- Ask before: deleting files you did not create, rewriting git history, pushing, or adding dependencies.
- Report failures with the real output. Do not claim success for steps you skipped.
