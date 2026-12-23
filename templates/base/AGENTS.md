# AGENTS.md

Instructions for AI coding agents (Claude Code, opencode, Codex, ...). `CLAUDE.md` just points here, so keep one copy.

## What this project is

<!-- One or two sentences: what it does and who it is for. -->

## Environment

- The toolchain comes from Nix + [devenv](https://devenv.sh): run `devenv shell` (or let direnv load it). Do not install global tools or change the toolchain outside `devenv.nix`.
- `make` lists the targets. They call the underlying commands, which work without make.

## Commands

- Format / check everything: `make format` or `make ci` (runs the git hooks on every file)
- Add the project's build, test and lint commands here once a language is set up.

## Conventions

- Match the surrounding code: naming, comment density, idiom. Prefer small, reviewable changes.
- Run `make ci` before saying something works. Git hooks (devenv `git-hooks`) run on commit.

## Boundaries

- Never commit secrets. Keep keys in `.env` (gitignored). Do not read or print `.env`.
- Ask before: deleting files you did not create, rewriting git history, pushing, or adding dependencies.
- Report failures with the real output. Do not claim success for steps you skipped.
