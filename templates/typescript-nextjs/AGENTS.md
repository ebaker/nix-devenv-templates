# AGENTS.md

Instructions for AI coding agents (Claude Code, opencode, Codex, ...). `CLAUDE.md` just points here, so keep one copy.

## What this project is

<!-- One or two sentences: what it does and who it is for. -->

A Next.js (App Router) app with a Postgres database: a notes API (`/api/notes`) and a page that lists and adds notes. It runs with plain Docker, and with devenv for development.

## Environment

- A fresh copy of this template is not a project yet: run `make bootstrap` once (it scaffolds with create-next-app). After that, ignore this note.
- [devenv](https://devenv.sh) provides the toolchain (recommended): run `devenv shell` or let direnv load it. Without Nix, install the tools listed in README "Without devenv"; `docker compose up --build` alone runs the app on http://localhost:3000 with Postgres. Docker itself is not provided by Nix. Change tool versions in `devenv.nix` and `.nvmrc` together (pnpm: `devEngines.packageManager` in `package.json`; Node also in the `Dockerfile`).
- Install what the project needs inside the project, never system- or user-wide: add command-line tools to `packages` in `devenv.nix` and libraries to the project's dependency file, not with `brew install`, `apt`, `npm install -g`, `pip install --user` or `cargo install`.
- `make` lists the targets. They call `pnpm run` scripts from `package.json` or `docker compose`, which work without make.

## Commands

- Install: `make install`; dev: `make dev` (starts Postgres in Docker, applies migrations, runs the dev server); `make db` starts just Postgres, `make psql` opens a shell in it; `make setup` creates `.env` (random Postgres password); `.env.example` lists the variables
- Test: `make test` (unit tests, no database; use `make test ARGS="lib/notes.test.ts"` to select a file); `make test-db` (integration tests against Postgres in Docker, applies the migrations first)
- Migrations: SQL files in `migrations/` (node-pg-migrate); `make migrate` applies them. Compose runs them in a `migrate` job before the app starts. Add a schema change as a new migration file, never by editing an applied one.
- Lint: `make lint` (Biome with the Next.js and React rule domains: lint + format check); format: `make format` (also sorts imports)
- Typecheck: `make typecheck` (`next typegen`, then `tsc`); build: `make build`
- CI: `make ci` (install, lint, typecheck, test, build); clean: `make clean`
- Stack: `make up`, `make down` (keeps the DB volume), `make reset` (deletes it), `make logs`; `make smoke` checks a running stack's API

## Conventions

- Commit messages follow Conventional Commits (`feat:`, `fix:`, `docs:`, `test:`, `chore:`, ...). devenv's commit-msg hook checks each one; `make commit-check` checks a range, and CI runs it on pushed commits.
- Route handlers live in `app/api/`, database code in `lib/db.ts`, pure logic in `lib/` with a `.test.ts` beside it (tests import with the `.ts` extension and need no database).
- Database code is in `lib/db.ts`; the schema lives only in `migrations/`. The Postgres image is pinned in `compose.yaml` and its volume mounts `/var/lib/postgresql`; major-version upgrades need a backup and the documented migration process, not just an image-tag change. Tests that need the database go in `tests/` (`*.test.ts`), unit tests beside the code in `lib/`.
- Match the surrounding code: naming, comment density, idiom. Prefer small, reviewable changes.
- Run `make ci` before saying something works; for API or database changes also run `make test-db` and `make up && make smoke`. Git hooks come from devenv `git-hooks` and format and lint on commit; without devenv there are none, so run `make ci` before pushing.

## Boundaries

- Never commit secrets. Keep keys in `.env` (gitignored). The compose file's Postgres password is a development default; set `POSTGRES_PASSWORD` when deploying.
- Ask before: deleting files you did not create, rewriting git history, pushing, or adding dependencies.
- Report failures with the real output. Do not claim success for steps you skipped.
