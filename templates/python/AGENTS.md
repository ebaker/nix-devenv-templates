# AGENTS.md

Instructions for AI coding agents (Claude Code, opencode, Codex, ...). `CLAUDE.md` just points here, so keep one copy.

## What this project is

<!-- One or two sentences: what it does and who it is for. -->

Python 3.15 with a venv managed by devenv (uv + pip).

## Environment

- The toolchain comes from Nix + [devenv](https://devenv.sh): run `devenv shell` (or let direnv load it). Do not install global tools or change the toolchain outside `devenv.nix`.
- `make` lists the targets. They call the ecosystem's own commands, so the underlying commands work without make.

## Commands

- Test: `make test` (pytest; `make test ARGS="-k name"` for one)
- Lint: `make lint` (ruff check + format check)
- Format: `make format` (ruff: fix, sort imports, format)
- Typecheck: `make typecheck` (ty)
- CI: `make ci` (lint, typecheck, test); clean: `make clean`
- Run: `python hello.py`

## Conventions

- Add dependencies to `requirements.txt`; the venv is rebuilt on shell entry.
- Lint rules live in `pyproject.toml` (E, F, I, B, UP). Type-hint public functions.
- Match the surrounding code: naming, comment density, idiom. Prefer small, reviewable changes.
- Run `make ci` before saying something works. Git hooks (devenv `git-hooks`) format and lint on commit.

## Boundaries

- Never commit secrets. Keep keys in `.env` (gitignored). Do not read or print `.env`.
- Ask before: deleting files you did not create, rewriting git history, pushing, or adding dependencies.
- Report failures with the real output. Do not claim success for steps you skipped.
