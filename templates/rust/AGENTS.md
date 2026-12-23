# AGENTS.md

Instructions for AI coding agents (Claude Code, opencode, Codex, ...). `CLAUDE.md` just points here, so keep one copy.

## What this project is

<!-- One or two sentences: what it does and who it is for. -->

A Rust binary crate using the toolchain from nixpkgs.

## Environment

- [devenv](https://devenv.sh) provides the toolchain (recommended): run `devenv shell` or let direnv load it. Without Nix, install the tools listed in README "Without devenv". Change tool versions in `devenv.nix` and `rust-toolchain.toml` together.
- Install what the project needs inside the project, never system- or user-wide: add command-line tools to `packages` in `devenv.nix` and libraries to the project's dependency file, not with `brew install`, `apt`, `npm install -g`, `pip install --user` or `cargo install`.
- `make` lists the targets. They call the ecosystem's own commands, so the underlying commands work without make.

## Commands

- Build: `make build`
- Test: `make test`
- Lint: `make lint` (`cargo lint`: clippy, warnings are errors)
- Format: `make format` (`cargo fmt`)
- Run: `make run`
- CI: `make ci` (format check, lint, test, build); clean: `make clean`

## Conventions

- Commit messages follow Conventional Commits (`feat:`, `fix:`, `docs:`, `test:`, `chore:`, ...). devenv's commit-msg hook checks each one; `make commit-check` checks a range, and CI runs it on pushed commits.
- Aliases live in `.cargo/config.toml`. Keep clippy clean; no `unwrap()` outside tests without a reason.
- Commit `Cargo.lock` with dependency changes; this is an application crate.
- Match the surrounding code: naming, comment density, idiom. Prefer small, reviewable changes.
- Run `make ci` before saying something works. Git hooks come from devenv `git-hooks` and format and lint on commit; without devenv there are none, so run `make ci` before pushing.

## Boundaries

- Never commit secrets. Keep keys in `.env` (gitignored). Do not read or print `.env`.
- Ask before: deleting files you did not create, rewriting git history, pushing, or adding dependencies.
- Report failures with the real output. Do not claim success for steps you skipped.
