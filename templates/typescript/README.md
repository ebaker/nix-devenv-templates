# TypeScript

Node 22, pnpm and TypeScript 7, managed by [devenv](https://devenv.sh).

## Quickstart

```sh
direnv allow   # or: devenv shell
make           # lists the targets
```

First run creates `devenv.lock`; commit it so everyone gets the same versions. Without direnv or make, `devenv shell` and the underlying commands work the same.

## Without Nix

Everything runs without Nix or devenv when the tools are on your `PATH`: `make` only wraps commands in `devenv shell --` if devenv is installed.

Install Node 22.18 or newer and pnpm. `pnpm install`, then `make` targets or `pnpm run lint|typecheck|test|build` as usual: Biome and TypeScript are npm dev dependencies.

## Included

| | |
|---|---|
| Node 22 + pnpm | dependencies in `package.json`; installed when you enter the shell. TypeScript and Biome are npm dev dependencies, so `pnpm run lint` and `pnpm run typecheck` work without Nix too (Node 22.18 or newer) |
| TypeScript 7 | strict, ESM (`NodeNext`); `make typecheck`, `make build` (to `dist/`) |
| Biome | lint, format and sorted imports (`biome.json`); `make lint`, `make fmt` |
| `node --test` | runs the `.test.ts` files directly, no build step (`make test`) |

`make ci` runs install, lint, typecheck, test and build.

## Layout

- `src/index.ts`, `src/index.test.ts`: placeholder code and test (import local files with the `.ts` extension; the build rewrites them)
- `package.json`: the scripts that `make` calls, so `pnpm run lint` works without make
- `devenv.nix`: the toolchain. Change the Node version with `package = pkgs.nodejs_22;`

## Make it yours

Replace the hello-world code, edit `AGENTS.md` (project description and conventions for AI agents), and delete this section. Git hooks (devenv `git-hooks`) format and lint on commit once you have entered the shell in a git repo; `.github/workflows/ci.yml` runs `make ci`.
