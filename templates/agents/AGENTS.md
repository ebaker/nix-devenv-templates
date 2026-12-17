# AGENTS.md

Instructions for AI coding agents (Claude Code, opencode, Codex, ...). `CLAUDE.md` just points here, so keep one copy.

## What this project is

<!-- One or two sentences: what it does, who it is for, the stack. -->

## Environment

- The toolchain comes from Nix + [devenv](https://devenv.sh): run `devenv shell` (or let direnv load it). Do not install global tools or change the toolchain outside `devenv.nix`.
- Commands you may need are listed by `devenv info` under "scripts".

## Commands

<!-- Replace with this project's real commands. -->
- Build:
- Test:
- Lint / format:
- Run:

## Conventions

- Match the surrounding code: naming, comment density, idiom.
- Prefer small, reviewable changes. Run the tests before saying something works.
- Report failures with the real output. Do not claim success for steps you skipped.

## Boundaries

- Never commit secrets. API keys live in `.env` (gitignored); `.env.example` lists the names only.
- Do not read or print `.env`.
- Ask before: deleting files you did not create, rewriting git history, pushing, or adding dependencies.
