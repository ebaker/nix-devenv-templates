# Next.js + Postgres

A Next.js (App Router, TypeScript) app with a Postgres database and a small notes API. It runs with plain Docker, so a reviewer needs no Nix, and it develops with [devenv](https://devenv.sh).

## Run it (Docker only)

```sh
docker compose up --build
```

Open http://localhost:3000. The API is `GET` and `POST /api/notes`; `scripts/smoke.sh` checks it against a running stack. `docker compose down -v` stops everything and deletes the database.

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

Install Node 22 and pnpm for development, and Docker for the database. `pnpm install`, then `make dev`, `make ci` and the rest work with the tools on your `PATH`; Biome and TypeScript are npm dev dependencies. The "Run it" path above needs only Docker.

## Included

| | |
|---|---|
| Next.js 16, React 19 | App Router; route handlers in `app/api/`; standalone build for Docker |
| Postgres 17 | `compose.yaml` with a healthcheck, bound to localhost; plain `pg` client in `lib/db.ts` |
| Migrations | SQL files in `migrations/` run by `node-pg-migrate`; compose applies them in a `migrate` job before the app starts; `make migrate` runs them locally |
| TypeScript 5 | strict, as `create-next-app` sets it up; `make typecheck` |
| Biome | lint, format and sorted imports, with the `next` and `react` rule domains (the config `create-next-app --biome` ships); `make lint`, `make fmt`. It is an npm dev dependency, so `pnpm lint` works without Nix |
| `node --test` | unit tests for the pure logic in `lib/` (`make test`, no database) and integration tests against real Postgres in `tests/` (`make test-db`) |
| Docker | multi-stage `Dockerfile` (non-root runtime); `make up`, `make down`, `make logs`, `make smoke` |

`make ci` runs install, lint, typecheck, test and build. `.github/workflows/ci.yml` also runs `make test-db`, and brings the Docker stack up and runs the smoke test.

## Layout

- `app/`: pages and route handlers (`app/api/notes/route.ts`)
- `lib/db.ts`: the Postgres pool and queries; `lib/notes.ts`: input validation, with tests beside it
- `migrations/`: SQL migrations; `tests/`: database integration tests
- `compose.yaml`, `Dockerfile`, `scripts/smoke.sh`, `.env.example`

## How it was made

Scaffolded with `create-next-app --ts --app --biome --empty --no-tailwind --use-pnpm`, then given the Postgres, migration, Docker, devenv and Make layers. `next.config.ts` has `cacheComponents` on (the Next.js 16 default), so database reads sit inside `<Suspense>` in `app/page.tsx`. To update, scaffold a fresh app with the same flags and re-apply those layers.

## Make it yours

Replace the notes example, edit `AGENTS.md`, and delete this section. The compose file's database password is a development default: set `POSTGRES_PASSWORD` when you deploy. Add schema changes as new files in `migrations/`; do not edit ones that have run. Git hooks (devenv `git-hooks`) format and lint on commit once you have entered the shell in a git repo.
