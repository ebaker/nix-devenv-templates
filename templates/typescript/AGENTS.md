# AGENTS.md

Instructions for AI coding agents (Claude Code, opencode, Codex, ...). `CLAUDE.md` just points here, so keep one copy.

## What this project is

<!-- One or two sentences: what it does and who it is for. -->

Node, pnpm and TypeScript (ESM, `NodeNext`). Versions: Node in `devenv.nix` and `.nvmrc`, pnpm in `devEngines.packageManager`, TypeScript in `package.json`.

## Environment

- [devenv](https://devenv.sh) provides the toolchain (recommended): run `devenv shell` or let direnv load it. Without Nix, install the tools listed in README "Without devenv". Change tool versions in `devenv.nix` and `.nvmrc` (pnpm: `devEngines.packageManager` in `package.json`) together.
- Install what the project needs inside the project, never system- or user-wide: add command-line tools to `packages` in `devenv.nix` and libraries to the project's dependency file, not with `brew install`, `apt`, `npm install -g`, `pip install --user` or `cargo install`.
- `make` lists the targets. They call the ecosystem's own commands, so the underlying commands work without make.

## Commands

- Install: `make install` (`pnpm install`)
- Test: `make test` (`node --test`, TypeScript runs directly); use `make test ARGS="src/index.test.ts"` to select a file
- Lint: `make lint` (Biome: lint + format check)
- Format: `make format` (Biome: fix, sort imports, format)
- Typecheck: `make typecheck`; build: `make build` (to `dist/`)
- CI: `make ci` (lint, typecheck, test, build); clean: `make clean`

## Conventions

- Commit messages follow Conventional Commits (`feat:`, `fix:`, `docs:`, `test:`, `chore:`, ...). devenv's commit-msg hook checks each one; `make commit-check` checks a range, and CI runs it on pushed commits.
- Import local files with the `.ts` extension; the build rewrites them.
- Scripts live in `package.json`; `biome.json` configures format and lint. The git hooks do not type-check: run `make typecheck` (or `make ci`) before committing.
- Match the surrounding code: naming, comment density, idiom. Prefer small, reviewable changes.
- Run `make ci` before saying something works. Git hooks come from devenv `git-hooks` and format and lint on commit; without devenv there are none, so run `make ci` before pushing.

## Boundaries

- Never commit secrets. Keep keys in `.env` (gitignored). Do not read or print `.env`.
- Ask before: deleting files you did not create, rewriting git history, pushing, or adding dependencies.
- Report failures with the real output. Do not claim success for steps you skipped.
