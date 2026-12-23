# React, TypeScript, and Vite

This template scaffolds the current official `create-vite` React and TypeScript starter, then adds Biome, Vitest, and a component test. Run bootstrap once from a Git repository; it needs network access.

## Start

```sh
mkdir my-vite-app
cd my-vite-app
git init
nix flake init -t github:ebaker/nix-devenv-templates#typescript-vite
direnv allow   # or: devenv shell
make bootstrap
make dev
```

Open <http://localhost:5173>. Bootstrap installs the generated dependencies and creates `pnpm-lock.yaml`. Commit it together with `devenv.lock` and the generated app.

## Commands and tests

- `make dev` starts Vite on `localhost` only. To reach it from another device, or from a Windows browser when WSL's localhost forwarding is off, run `make dev ARGS="--host"`, which listens on all interfaces. `make build` typechecks and creates the production build; `make preview` serves it locally.
- `make test` runs Vitest with jsdom and React Testing Library; use `make test ARGS="src/App.test.tsx"` to select a file.
- `make lint` checks Biome; `make format` formats the project.
- `make typecheck` checks TypeScript; `make ci` runs install, lint, typecheck, tests, and build.

The upstream counter test is in `src/`. Add component behavior tests with Vitest and React Testing Library. After replacing the starter page, update `AGENTS.md` with the project description and test guidance.

## Without devenv

Collaborators and CI jobs without Nix install the tools themselves; Make then runs them from `PATH`, and `make ci` is the same entry point.

- Node 26 and pnpm 12. `.nvmrc` names the Node major; `nvm use`, `fnm use` and `mise install` read it.
- pnpm: `npm install -g pnpm@12`, or your package manager's pnpm. `package.json` pins pnpm 12.x with `devEngines.packageManager`, and `pnpm-lock.yaml` records the exact version; pnpm 11 and later switch to it automatically (`onFail: "download"`). pnpm 10 ignores the pin, so use 11 or later.

In a bootstrapped project:

```sh
pnpm install --frozen-lockfile
make ci
```

`make bootstrap` itself also works without Nix; it needs network access to fetch the current `create-vite` release. The `create-vite` canary workflow checks that the bootstrap script still matches the upstream output. Git hooks come from devenv, so without it there are none: run `make ci` before pushing. The Node version is set in `devenv.nix` and `.nvmrc`; change them together.
