# AGENTS.md

Instructions for AI coding agents (Claude Code, opencode, Codex, ...). `CLAUDE.md` just points here, so keep one copy.

## What this project is

<!-- One or two sentences: what it does and who it is for. -->

## Environment

- [devenv](https://devenv.sh) provides the toolchain (recommended): run `devenv shell` or let direnv load it. Without Nix, install the tools listed in README "Without devenv". Change tool versions in `devenv.nix` and the language's version file (once you add one) together.
- Install what the project needs inside the project, never system- or user-wide: add command-line tools to `packages` in `devenv.nix` and libraries to the project's dependency file, not with `brew install`, `apt`, `npm install -g`, `pip install --user` or `cargo install`.
- `make` lists the targets. They call the underlying commands, which work without make.

## Commands

- CI: `make ci` (the project's own checks; placeholders until a language is set up)
- Format: `make format` (the language formatter; placeholder until a language is set up)
- Git hooks on every file: `make hooks` (needs devenv)
- Add the project's build, test and lint commands here once a language is set up.

## Conventions

- Commit messages follow Conventional Commits (`feat:`, `fix:`, `docs:`, `test:`, `chore:`, ...). devenv's commit-msg hook checks each one; `make commit-check` checks a range, and CI runs it on pushed commits.
- Match the surrounding code: naming, comment density, idiom. Prefer small, reviewable changes.
- New checks go in Makefile targets that call the tools directly and are included in `ci`; keep `devenv.nix` and the standard version file in step; update README "Without devenv". Do not make a check exist only as a git hook.
- Run `make ci` before saying something works. Git hooks come from devenv `git-hooks`; without devenv there are none, so run `make ci` before pushing.

## Boundaries

- Never commit secrets. Keep keys in `.env` (gitignored). Do not read or print `.env`.
- Ask before: deleting files you did not create, rewriting git history, pushing, or adding dependencies.
- Report failures with the real output. Do not claim success for steps you skipped.
