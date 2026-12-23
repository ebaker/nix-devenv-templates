# AGENTS.md

Instructions for AI coding agents (Claude Code, opencode, Codex, ...). `CLAUDE.md` just points here, so keep one copy.

## What this project is

<!-- One or two sentences: what it does and who it is for. -->

A Rust binary crate using the toolchain from nixpkgs.

## Environment

- The toolchain comes from Nix + [devenv](https://devenv.sh): run `devenv shell` (or let direnv load it). Do not install global tools or change the toolchain outside `devenv.nix`.
- `make` lists the targets. They call the ecosystem's own commands, so the underlying commands work without make.

## Commands

- Build: `make build`
- Test: `make test`
- Lint: `make lint` (`cargo lint`: clippy, warnings are errors)
- Format: `make format` (`cargo fmt`)
- Run: `make run`
- CI: `make ci` (format check, lint, test, build); clean: `make clean`

## Conventions

- Aliases live in `.cargo/config.toml`. Keep clippy clean; no `unwrap()` outside tests without a reason.
- Commit `Cargo.lock` with dependency changes; this is an application crate.
- Match the surrounding code: naming, comment density, idiom. Prefer small, reviewable changes.
- Run `make ci` before saying something works. Git hooks (devenv `git-hooks`) format and lint on commit.

## Boundaries

- Never commit secrets. Keep keys in `.env` (gitignored). Do not read or print `.env`.
- Ask before: deleting files you did not create, rewriting git history, pushing, or adding dependencies.
- Report failures with the real output. Do not claim success for steps you skipped.
