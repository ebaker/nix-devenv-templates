# TypeScript project

A Node project using pnpm and TypeScript, set up with [devenv](https://devenv.sh). Biome handles formatting and linting; Node's built-in test runner runs the tests directly from TypeScript.

Created from the [`typescript` template](https://github.com/ebaker/nix-devenv-templates/tree/main/templates/typescript) in nix-devenv-templates.

## Set up from the template

> [!NOTE]
> One-time steps for whoever creates the project. Delete this section afterwards.

```sh
mkdir my-project && cd my-project
git init
nix flake init -t github:ebaker/nix-devenv-templates#typescript
make ci
```

1. Commit the template files together with the generated `devenv.lock`. Commit messages follow [Conventional Commits](https://www.conventionalcommits.org), for example `git commit -m "chore: initialize project from template"`.
2. Replace `src/index.ts` and `src/index.test.ts` with your code and tests, set `name` in `package.json`, and replace the title and description above with your project's.
3. Update `AGENTS.md` with the project's purpose, commands and conventions.

## Requirements

[Nix and devenv](https://devenv.sh/getting-started/), and optionally [direnv](https://direnv.net). To work without Nix, see [Without devenv](#without-devenv).

## Get started

```sh
direnv allow   # or: devenv shell
make ci
```

`make` targets enter devenv on their own when it is installed. Commit `pnpm-lock.yaml` with dependency changes so package versions stay reproducible.

## Commands

- `make install` installs dependencies.
- `make test` runs `src/*.test.ts` with `node --test`; use `make test ARGS="src/index.test.ts"` to select a file.
- `make lint` checks Biome; `make format` formats and sorts imports.
- `make typecheck` runs TypeScript without emitting files; `make build` writes to `dist/`.
- `make ci` installs dependencies, then runs lint, typecheck, tests and build.
- `make commit-check` checks that commit messages follow [Conventional Commits](https://www.conventionalcommits.org): by default the commits not yet on `origin/main`, or `RANGE=<rev-range>`. devenv's commit-msg hook checks each message as you commit, and CI checks the pushed commits.

Import local TypeScript files with the `.ts` extension; the build rewrites those imports.

## Project layout

- `src/`: the code, with tests beside it as `*.test.ts`.
- `package.json`, `pnpm-lock.yaml`: dependencies and scripts.
- `biome.json`, `tsconfig.json`: lint, format and compiler settings.
- `devenv.nix`, `devenv.yaml`: the development environment and git hooks.
- `.nvmrc`: the Node version, for tools outside devenv.

## Without devenv

Collaborators and CI jobs without Nix install the tools themselves; Make then runs them from `PATH`, and `make ci` is the same entry point.

- Node: the major version in `.nvmrc`, which `nvm use`, `fnm use` and `mise install` read.
- pnpm 11 or later: `npm install -g pnpm`, or your package manager's pnpm. pnpm switches to the version that `devEngines.packageManager` in `package.json` pins (`onFail: "download"`), and `pnpm-lock.yaml` records the exact version. pnpm 10 ignores the pin.

```sh
pnpm install --frozen-lockfile
make ci
```

TypeScript and Biome are project dependencies, so those checks do not need Nix. Git hooks come from devenv, so without it there are none: run `make ci` before pushing. The Node version is set in `devenv.nix` (`languages.javascript.package`) and `.nvmrc`; change them together.

Optional: [convco](https://github.com/convco/convco) for `make commit-check` (`cargo install convco`, Homebrew's `convco`, or a release binary). Without devenv there is no commit-msg hook, so CI's check is what enforces commit messages.

### CI without Nix

The generated `.github/workflows/ci.yml` uses devenv. A job without Nix runs the same steps with the regular installers:

1. `actions/setup-node` with `node-version-file: .nvmrc`.
2. `npm install -g pnpm`, then `pnpm install --frozen-lockfile`.
3. `make ci`.
