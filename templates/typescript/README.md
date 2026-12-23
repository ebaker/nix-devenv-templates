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

Install Node 26 and pnpm, then run `pnpm install` and the same Make targets or package scripts. TypeScript and Biome are project dependencies, so those checks do not need Nix. The Node version is selected in `devenv.nix` under `languages.javascript.package`.
