# Next.js and Postgres project

A Next.js App Router app with a small notes API, PostgreSQL, SQL migrations, and unit and database tests, set up with [devenv](https://devenv.sh).

Created from the [`typescript-nextjs` template](https://github.com/ebaker/nix-devenv-templates/tree/main/templates/typescript-nextjs) in nix-devenv-templates.

## Set up from the template

> [!NOTE]
> One-time steps for whoever creates the project. Delete this section afterwards.

The template does not include the Next.js starter itself: `make bootstrap` generates it with the current `create-next-app` release, then applies this project's layers. Run it once, from a Git repository, with network access:

```sh
mkdir my-next-app && cd my-next-app
git init
nix flake init -t github:ebaker/nix-devenv-templates#typescript-nextjs
make bootstrap
make ci
```

1. Commit the generated app, `pnpm-lock.yaml` and `devenv.lock`. `.env` is ignored. Commit messages follow [Conventional Commits](https://www.conventionalcommits.org), for example `git commit -m "chore: initialize project from template"`.
2. Replace the notes example, the page title in `app/layout.tsx`, and the title and description above with your project's.
3. Update `AGENTS.md` with the application's purpose, relevant Next.js guidance, commands and test locations.

`CREATE_NEXT_APP_VERSION` selects a specific `create-next-app` release.

## Requirements

[Nix and devenv](https://devenv.sh/getting-started/), and optionally [direnv](https://direnv.net). Docker with Compose for the database-backed commands; unit tests and `make ci` do not need it. To work without Nix, see [Without devenv](#without-devenv).

## Get started

```sh
direnv allow   # or: devenv shell
make dev
```

Open <http://localhost:3000>. `make dev` creates a local `.env` with a random development database password, starts Postgres in Docker, applies migrations, and starts Next.js. `make` targets enter devenv on their own when it is installed.

## Commands

For development, use `make dev`. To run the full app and database in containers, use `make up`, then `make smoke` to check the notes API. `make down` stops the Compose stack and keeps its database volume. `make reset` stops it **and deletes the database volume**; use it only when that local database can be discarded.

- `make test` runs unit tests without a database; use `make test ARGS="lib/notes.test.ts"` to select a file.
- `make test-db` starts Postgres, applies migrations, and runs database integration tests.
- `make migrate` applies new SQL files from `migrations/`; do not edit a migration that has already run.
- `make lint`, `make format` and `make typecheck` run Biome and TypeScript checks.
- `make ci` runs install, lint, typecheck, unit tests and production build. CI also runs the database tests and container smoke test.
- `make commit-check` checks that commit messages follow [Conventional Commits](https://www.conventionalcommits.org): by default the commits not yet on `origin/main`, or `RANGE=<rev-range>`. devenv's commit-msg hook checks each message as you commit, and CI checks the pushed commits.

## Project layout

- `app/`: pages and API routes.
- `lib/`: database access, note validation and unit-tested handlers, with their tests beside them.
- `migrations/`: versioned SQL schema changes. Add schema changes as new files.
- `tests/`: Postgres integration tests.
- `compose.yaml`, `Dockerfile`: the database and the non-root production app image.
- `devenv.nix`, `devenv.yaml`: the development environment and git hooks.
- `.nvmrc`: the Node version, for tools outside devenv.
- `scripts/bootstrap.mjs`: the one-time scaffold script. Remove it once you no longer need to regenerate the starter.

## Without devenv

Collaborators and CI jobs without Nix install the tools themselves; Make then runs them from `PATH`, and `make ci` is the same entry point. `docker compose up --build` alone runs the whole app without any of them.

- Node: the major version in `.nvmrc`, which `nvm use`, `fnm use` and `mise install` read.
- pnpm 11 or later: `npm install -g pnpm`, or your package manager's pnpm. pnpm switches to the version that `devEngines.packageManager` in `package.json` pins (`onFail: "download"`), and `pnpm-lock.yaml` records the exact version. pnpm 10 ignores the pin.
- Make, and Docker with Compose for `make dev`, `make test-db` and `make up`.

```sh
pnpm install --frozen-lockfile
make ci
```

Git hooks come from devenv, so without it there are none: run `make ci` before pushing. The Node version is set in `devenv.nix` (`languages.javascript.package`), `.nvmrc` and the `Dockerfile`'s `FROM node:` lines; change them together. The `Dockerfile` installs pnpm from the `devEngines` range.

Optional: [convco](https://github.com/convco/convco) for `make commit-check` (`cargo install convco`, Homebrew's `convco`, or a release binary). Without devenv there is no commit-msg hook, so CI's check is what enforces commit messages.

### CI without Nix

The generated `.github/workflows/ci.yml` uses devenv. A job without Nix runs the same steps with the regular installers:

1. `actions/setup-node` with `node-version-file: .nvmrc`.
2. `npm install -g pnpm`, then `pnpm install --frozen-lockfile`.
3. `make ci`.

## Notes

- The local Compose password is only a development default; configure real deployments with protected secrets.
- A PostgreSQL major-version upgrade of an existing volume needs a backup and the documented migration process (dump and restore, or `pg_upgrade`); the image's data-directory layout can also change between majors.
