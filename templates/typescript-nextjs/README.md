# Next.js + Postgres

> **First run `make bootstrap`** (once, in a git repo). This template does not contain Next.js itself: the script runs the current `create-next-app`, then adds the Postgres, migration, Docker and test layers on top. It needs network access. Afterwards everything is plain files you commit; delete this note and `scripts/bootstrap.mjs`.

A Next.js (App Router, TypeScript) app with a Postgres database and a small notes API. It runs with plain Docker, so a reviewer needs no Nix, and it develops with [devenv](https://devenv.sh).

## Run it (Docker only)

```sh
docker compose up --build
```

Open http://localhost:3000. The API is `GET` and `POST /api/notes`; `sh scripts/smoke.sh` checks it against a running stack. `docker compose down -v` stops everything and deletes the database.

## Develop it (devenv)

```sh
direnv allow   # or: devenv shell
make           # lists the targets
make dev       # creates .env (random Postgres password), starts Postgres in Docker, migrates, runs the dev server on :3000
make up        # or: the whole stack in Docker, like "Run it" above
```

First run creates `devenv.lock`; commit it so everyone gets the same versions. Docker itself is not provided by Nix: install Docker Desktop on a Mac, or enable `virtualisation.docker` on NixOS.

## Without Nix

Everything runs without Nix or devenv when the tools are on your `PATH`: `make` only wraps commands in `devenv shell --` if devenv is installed.

Install Node 26 LTS and pnpm for development, and Docker for the database. `pnpm install`, then `make dev`, `make ci` and the rest work with the tools on your `PATH`; Biome and TypeScript are npm dev dependencies. The "Run it" path above needs only Docker.

## Included

| | |
|---|---|
| Next.js 16, React 19 | App Router; route handlers in `app/api/`; standalone build for Docker |
| Postgres 18.7 | `compose.yaml` with a healthcheck, bound to localhost and mounted at `/var/lib/postgresql` as required by the 18+ image layout; plain `pg` client in `lib/db.ts` |
| Migrations | SQL files in `migrations/` run by `node-pg-migrate`; compose applies them in a `migrate` job before the app starts; `make migrate` runs them locally |
| TypeScript | strict, as `create-next-app` sets it up; `make typecheck` |
| Biome | lint, format and sorted imports, with the `next` and `react` rule domains (the config `create-next-app --biome` ships); `make lint`, `make fmt`. It is an npm dev dependency, so `pnpm lint` works without Nix |
| `node --test` | unit tests for the pure logic in `lib/` (`make test`, no database) and integration tests against real Postgres in `tests/` (`make test-db`) |
| Docker | multi-stage `Dockerfile` (non-root runtime); `make up`, `make down`, `make logs`, `make smoke` |

`make ci` runs install, lint, typecheck, test and build. `.github/workflows/ci.yml` also runs `make test-db`, and brings the Docker stack up and runs the smoke test.

## Layout

- `app/`: pages and route handlers (`app/api/notes/route.ts`)
- `lib/db.ts`: the Postgres pool and queries; `lib/notes.ts`: input validation, with tests beside it
- `migrations/`: SQL migrations; `tests/`: database integration tests
- `compose.yaml`, `Dockerfile`, `sh scripts/smoke.sh`, `.env.example`

## How it was made

`make bootstrap` (`scripts/bootstrap.mjs`) runs `create-next-app@latest --ts --app --biome --empty --no-tailwind --use-pnpm`, copies its output next to the files in this template (ours win), then patches `package.json` (scripts, a pinned pnpm), `next.config.ts` (`output: "standalone"`), `tsconfig.json` (`allowImportingTsExtensions`) and `AGENTS.md` (Next.js's own block goes first), and installs `pg`, `node-pg-migrate` and `@types/pg`. Set `CREATE_NEXT_APP_VERSION` to pin another create-next-app version. The script stops at the first problem and says what to check: a file it patches changed shape, or the finished project fails its own typecheck, lint or tests. It skips work already done, so after a fix you can simply re-run `make bootstrap`; it refuses once `node-pg-migrate` is in `package.json`. `next.config.ts` has `cacheComponents` on (the Next.js 16 default), so database reads sit inside `<Suspense>` in `app/page.tsx`.

## Make it yours

Replace the notes example, edit `AGENTS.md`, and delete this section. The compose file's database password is a development default: set `POSTGRES_PASSWORD` when you deploy. Add schema changes as new files in `migrations/`; do not edit ones that have run. The Postgres 18 image uses a new data directory layout; existing projects upgrading from Postgres 17 must back up the database and follow the official major-version migration process instead of changing the image tag while reusing the old volume. Git hooks (devenv `git-hooks`) format and lint on commit once you have entered the shell in a git repo.
