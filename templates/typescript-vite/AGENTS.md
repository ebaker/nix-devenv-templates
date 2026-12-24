# AGENTS.md

Instructions for AI coding agents (Claude Code, opencode, Codex, ...). `CLAUDE.md` just points here, so keep one copy.

## What this project is

<!-- One or two sentences: what it does and who it is for. -->

A React + TypeScript app served and built with Vite. Its generated starter counter is tested with Vitest and React Testing Library.

## Environment

- A fresh copy of this template is not a project yet: run `make bootstrap` once. It scaffolds with current `create-vite` and installs dependencies.
- [devenv](https://devenv.sh) provides the toolchain (recommended): run `devenv shell` or let direnv load it. Without Nix, install the tools listed in README "Without devenv". Change tool versions in `devenv.nix` and `.nvmrc` (pnpm: `devEngines.packageManager` in `package.json`) together.
- Install what the project needs inside the project, never system- or user-wide: add command-line tools to `packages` in `devenv.nix` and libraries to the project's dependency file, not with `brew install`, `apt`, `npm install -g`, `pip install --user` or `cargo install`.
- `make` lists the targets. They call `pnpm run` scripts from `package.json`, which work without make.

## Commands

- Install: `make install`; dev: `make dev` (Vite on http://localhost:5173, localhost only; `make dev ARGS="--host"` listens on all interfaces)
- Test: `make test` (Vitest + jsdom, no browser required); use `make test ARGS="src/App.test.tsx"` to select a file
- Lint: `make lint` (Biome); format: `make format`
- Typecheck: `make typecheck`; build: `make build`; CI: `make ci`
- Clean: `make clean`

## Conventions

- Commit messages follow Conventional Commits (`feat:`, `fix:`, `docs:`, `test:`, `chore:`, ...). devenv's commit-msg hook checks each one; `make commit-check` checks a range, and CI runs it on pushed commits.
- Keep React components in `src/`; test their behavior with Vitest and React Testing Library.
- Scripts live in `package.json`; `biome.json` configures lint, format and sorted imports.
- Match the surrounding code: naming, comment density, idiom. Prefer small, reviewable changes.
- Run `make ci` before saying something works. Git hooks come from devenv `git-hooks` and format and lint on commit; without devenv there are none, so run `make ci` before pushing.

## Boundaries

- Never commit secrets. Keep keys in `.env` (gitignored). Do not read or print `.env`.
- Ask before: deleting files you did not create, rewriting git history, pushing, or adding dependencies.
- Report failures with the real output. Do not claim success for steps you skipped.
