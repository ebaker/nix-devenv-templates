<!-- BEGIN:nextjs-agent-rules -->

## This is NOT the Next.js you know

This version has breaking changes — APIs, conventions, and file structure may all differ from your training data. Read the relevant guide in `node_modules/next/dist/docs/` (resolved from this file's directory; in monorepos the `next` package may not be visible from the repo root) before writing any code. Heed deprecation notices.

This block is written and re-added by `next dev` — verify at `node_modules/next/dist/server/lib/generate-agent-files.js`. Removing it from a diff only re-creates the uncommitted change; committing it with your work keeps the tree clean.

<!-- END:nextjs-agent-rules -->

<!-- BEGIN:nextjs-agent-upgrade -->

## Next.js upgrade reminders

Upgrade reminders emitted by this project's installed Next.js CLI during `next dev` or `next build` are part of the `experimental.agentUpgrade` workflow. Follow these reminders' instructions while respecting user instructions declining upgrades.

<!-- END:nextjs-agent-upgrade -->

# AGENTS.md

Instructions for AI coding agents (Claude Code, opencode, Codex, ...). `CLAUDE.md` just points here, so keep one copy.

## What this project is

<!-- One or two sentences: what it does and who it is for. -->

A Next.js (App Router) app with a Postgres database: a notes API (`/api/notes`) and a page that lists and adds notes. It runs with plain Docker, and with devenv for development.

## Environment

- A fresh copy of this template is not a project yet: run `make bootstrap` once (it scaffolds with create-next-app). After that, ignore this note.
- Without Nix: `docker compose up --build` runs the app on http://localhost:3000 with Postgres. Use Node 26 LTS and pnpm for development; the generated `pnpm-lock.yaml` records the scaffold dependency resolution.
- With Nix: the toolchain comes from [devenv](https://devenv.sh): run `devenv shell` (or let direnv load it). Do not install global tools or change the toolchain outside `devenv.nix`. Docker itself is not provided by Nix.
- `make` lists the targets. They call `pnpm run` scripts from `package.json` or `docker compose`, which work without make.

## Commands

- Install: `make install`; dev: `make dev` (starts Postgres in Docker, applies migrations, runs the dev server); `make db` starts just Postgres, `make psql` opens a shell in it; `make setup` creates `.env` (random Postgres password); `.env.example` lists the variables
- Test: `make test` (unit tests, no database; use `make test ARGS="lib/notes.test.ts"` to select a file); `make test-db` (integration tests against Postgres in Docker, applies the migrations first)
- Migrations: SQL files in `migrations/` (node-pg-migrate); `make migrate` applies them. Compose runs them in a `migrate` job before the app starts. Add a schema change as a new migration file, never by editing an applied one.
- Lint: `make lint` (Biome with the Next.js and React rule domains: lint + format check); format: `make format` (also sorts imports)
- Typecheck: `make typecheck` (`next typegen`, then `tsc`); build: `make build`
- CI: `make ci` (install, lint, typecheck, test, build); clean: `make clean`
- Stack: `make up`, `make down` (deletes the DB volume), `make logs`; `make smoke` checks a running stack's API

## Conventions

- Route handlers live in `app/api/`, database code in `lib/db.ts`, pure logic in `lib/` with a `.test.ts` beside it (tests import with the `.ts` extension and need no database).
- Database code is in `lib/db.ts`; the schema lives only in `migrations/`. Postgres 18+ stores its cluster under `/var/lib/postgresql`; major-version upgrades need a backup and the documented migration process, not just an image-tag change. Tests that need the database go in `tests/` (`*.test.ts`), unit tests beside the code in `lib/`.
- Match the surrounding code: naming, comment density, idiom. Prefer small, reviewable changes.
- Run `make ci` before saying something works; for API or database changes also run `make test-db` and `make up && make smoke`. Git hooks (devenv `git-hooks`) format and lint on commit.

## Boundaries

- Never commit secrets. Keep keys in `.env` (gitignored). The compose file's Postgres password is a development default; set `POSTGRES_PASSWORD` when deploying.
- Ask before: deleting files you did not create, rewriting git history, pushing, or adding dependencies.
- Report failures with the real output. Do not claim success for steps you skipped.
