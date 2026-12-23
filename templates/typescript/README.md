# TypeScript

A Node 26 project using pnpm and TypeScript 7, managed with [devenv](https://devenv.sh). Biome handles formatting and linting; Node's built-in test runner runs the tests directly from TypeScript.

## Start

```sh
git init
nix flake init -t github:ebaker/nix-devenv-templates#typescript
direnv allow   # or: devenv shell
make ci
```

Commit `devenv.lock` and `pnpm-lock.yaml` so the tool and package versions remain reproducible.

## Commands and tests

- `make install` installs dependencies.
- `make test` runs `src/*.test.ts` with `node --test`; use `make test ARGS="src/index.test.ts"` to select a file.
- `make lint` checks Biome; `make format` formats and sorts imports.
- `make typecheck` runs TypeScript without emitting files; `make build` writes to `dist/`.
- `make ci` installs dependencies, then runs lint, typecheck, tests, and build.

The example function and test are in `src/index.ts` and `src/index.test.ts`. Import local TypeScript files with the `.ts` extension; the build rewrites those imports. Update `AGENTS.md` with project-specific commands and conventions.

## Without devenv

Collaborators and CI jobs without Nix install the tools themselves; Make then runs them from `PATH`, and `make ci` is the same entry point.

- Node 26 and pnpm 12. `.nvmrc` names the Node major; `nvm use`, `fnm use` and `mise install` read it.
- pnpm: `npm install -g pnpm@12`, or your package manager's pnpm. `package.json` pins pnpm 12.x with `devEngines.packageManager`, and `pnpm-lock.yaml` records the exact version; pnpm 11 and later switch to it automatically (`onFail: "download"`). pnpm 10 ignores the pin, so use 11 or later.

```sh
pnpm install --frozen-lockfile
make ci
```

TypeScript and Biome are project dependencies, so those checks do not need Nix. Git hooks come from devenv, so without it there are none: run `make ci` before pushing. The Node version is set in `devenv.nix` (`languages.javascript.package`) and `.nvmrc`; change them together.

### CI without Nix

The generated `.github/workflows/ci.yml` uses devenv. A job with the regular installers instead runs the same steps:

```yaml
jobs:
  ci:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1
      - uses: actions/setup-node@8fccf151e3ba8038c300f83b40c8fd1e94f9c5ce # v7.2.0
        with:
          node-version-file: .nvmrc
      - run: npm install -g pnpm@12
      - run: pnpm install --frozen-lockfile
      - run: make ci
```
