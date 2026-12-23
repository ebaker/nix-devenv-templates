# React, TypeScript and Vite project

A React and TypeScript app built with Vite, with Biome, Vitest and React Testing Library, set up with [devenv](https://devenv.sh).

Created from the [`typescript-vite` template](https://github.com/ebaker/nix-devenv-templates/tree/main/templates/typescript-vite) in nix-devenv-templates.

## Set up from the template

> [!NOTE]
> One-time steps for whoever creates the project. Delete this section afterwards.

The template does not include the app itself: `make bootstrap` scaffolds the current official `create-vite` React and TypeScript starter, then adds Biome, Vitest and a component test. Run it once, from a Git repository, with network access:

```sh
mkdir my-vite-app && cd my-vite-app
git init
nix flake init -t github:ebaker/nix-devenv-templates#typescript-vite
make bootstrap
make ci
```

1. Commit the generated app, `pnpm-lock.yaml` and `devenv.lock`. Commit messages follow [Conventional Commits](https://www.conventionalcommits.org), for example `git commit -m "chore: initialize project from template"`.
2. Replace the starter page and its counter test, and the title and description above with your project's.
3. Update `AGENTS.md` with the project description and test guidance.

`make bootstrap` also works without Nix. `CREATE_VITE_VERSION` selects a specific `create-vite` release.

## Requirements

[Nix and devenv](https://devenv.sh/getting-started/), and optionally [direnv](https://direnv.net). To work without Nix, see [Without devenv](#without-devenv).

## Get started

```sh
direnv allow   # or: devenv shell
make dev
```

Open <http://localhost:5173>. `make` targets enter devenv on their own when it is installed.

## Commands

- `make dev` starts Vite on `localhost` only. To reach it from another device, or from a Windows browser when WSL's localhost forwarding is off, run `make dev ARGS="--host"`, which listens on all interfaces.
- `make build` typechecks and creates the production build; `make preview` serves it locally.
- `make test` runs Vitest with jsdom and React Testing Library; use `make test ARGS="src/App.test.tsx"` to select a file.
- `make lint` checks Biome; `make format` formats the project.
- `make typecheck` checks TypeScript; `make ci` runs install, lint, typecheck, tests and build.
- `make commit-check` checks that commit messages follow [Conventional Commits](https://www.conventionalcommits.org): by default the commits not yet on `origin/main`, or `RANGE=<rev-range>`. devenv's commit-msg hook checks each message as you commit, and CI checks the pushed commits.

## Project layout

- `src/`: the app, with component tests beside it (`App.test.tsx`).
- `index.html`, `vite.config.ts`: the Vite entry page and configuration.
- `package.json`, `pnpm-lock.yaml`: dependencies and scripts.
- `biome.json`: lint and format settings.
- `devenv.nix`, `devenv.yaml`: the development environment and git hooks.
- `.nvmrc`: the Node version, for tools outside devenv.
- `scripts/bootstrap.mjs`: the one-time scaffold script. It refuses to run again; remove it once you no longer need it.

## Without devenv

Collaborators and CI jobs without Nix install the tools themselves; Make then runs them from `PATH`, and `make ci` is the same entry point.

- Node: the major version in `.nvmrc`, which `nvm use`, `fnm use` and `mise install` read.
- pnpm 11 or later: `npm install -g pnpm`, or your package manager's pnpm. pnpm switches to the version that `devEngines.packageManager` in `package.json` pins (`onFail: "download"`), and `pnpm-lock.yaml` records the exact version. pnpm 10 ignores the pin.

```sh
pnpm install --frozen-lockfile
make ci
```

Git hooks come from devenv, so without it there are none: run `make ci` before pushing. The Node version is set in `devenv.nix` (`languages.javascript.package`) and `.nvmrc`; change them together.

Optional: [convco](https://github.com/convco/convco) for `make commit-check` (`cargo install convco`, Homebrew's `convco`, or a release binary). Without devenv there is no commit-msg hook, so CI's check is what enforces commit messages.

### CI without Nix

The generated `.github/workflows/ci.yml` uses devenv. A job without Nix runs the same steps with the regular installers:

1. `actions/setup-node` with `node-version-file: .nvmrc`.
2. `npm install -g pnpm`, then `pnpm install --frozen-lockfile`.
3. `make ci`.
