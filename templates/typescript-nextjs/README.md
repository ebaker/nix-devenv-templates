# Next.js and Postgres

A Next.js App Router project with a small notes API, PostgreSQL, migrations, and tests. This template generates the app from the current `create-next-app` release, then applies this project's layers. Run bootstrap once from a Git repository; it needs network access.

## Start

```sh
mkdir my-next-app
cd my-next-app
git init
nix flake init -t github:ebaker/nix-devenv-templates#typescript-nextjs
direnv allow   # or: devenv shell
make bootstrap
make dev
```

Open <http://localhost:3000>. `make dev` creates a local `.env` with a random development database password, starts Postgres in Docker, applies migrations, and starts Next.js. Commit `devenv.lock` and `pnpm-lock.yaml`; `.env` is ignored.

## Run and test

For development, use `make dev`. To run the full app and database in containers, use `make up`, then `make smoke` to check the notes API. `make down` stops the Compose stack and keeps its database volume. `make reset` stops it **and deletes the database volume**; use it only when that local database can be discarded.

- `make test` runs unit tests without a database; use `make test ARGS="lib/notes.test.ts"` to select a file.
- `make test-db` starts Postgres, applies migrations, and runs database integration tests.
- `make migrate` applies new SQL files from `migrations/`; do not edit a migration that has already run.
- `make lint`, `make format`, and `make typecheck` run Biome and TypeScript checks.
- `make ci` runs install, lint, typecheck, unit tests, and production build. CI also runs the database tests and container smoke test.

Docker is needed for database-backed commands but not for unit tests or `make ci`. Nix/devenv supplies the development tools; Docker remains a separate requirement.

## Without devenv

Collaborators and CI jobs without Nix install the tools themselves; Make then runs them from `PATH`, and `make ci` is the same entry point. `docker compose up --build` alone runs the whole app without any of them.

- Node 26 and pnpm 12. `.nvmrc` names the Node major; `nvm use`, `fnm use` and `mise install` read it.
- pnpm: `npm install -g pnpm@12`, or your package manager's pnpm. `package.json` pins pnpm 12.x with `devEngines.packageManager`, and `pnpm-lock.yaml` records the exact version; pnpm 11 and later switch to it automatically (`onFail: "download"`). pnpm 10 ignores the pin, so use 11 or later.
- Make, and Docker with Compose for `make dev`, `make test-db` and `make up`.

In a bootstrapped project:

```sh
pnpm install --frozen-lockfile
make ci
```

Git hooks come from devenv, so without it there are none: run `make ci` before pushing. The Node version is set in `devenv.nix`, `.nvmrc` and the `Dockerfile`'s `FROM node:` lines; change them together. The `Dockerfile` installs pnpm from the `devEngines` range.

## Project map

- `app/`: pages and API routes.
- `lib/`: database access, note validation, and unit-tested handlers.
- `migrations/`: versioned SQL schema changes.
- `tests/`: Postgres integration tests.
- `compose.yaml` and `Dockerfile`: the database and non-root production app image.
- `scripts/bootstrap.mjs`: scaffold and integration script. Remove it after bootstrap if you no longer need to regenerate the starter.

Keep pure logic tests beside the code in `lib/`; put tests that need Postgres in `tests/`. Add schema changes as new migrations. The local Compose password is only a development default; configure real deployments with protected secrets. PostgreSQL 18 uses a changed data-directory layout, so upgrading an existing volume from PostgreSQL 17 requires a backup and the documented major-version migration process.

After replacing the notes example, update `AGENTS.md` with the application's purpose, relevant Next.js guidance, commands, and test locations. The bootstrap script tracks the current upstream starter; the canary workflow checks it for drift.
