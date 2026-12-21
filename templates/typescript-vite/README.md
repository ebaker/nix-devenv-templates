# React + TypeScript + Vite

> **First run `make bootstrap`** (once, in a git repo). This template scaffolds the current official `create-vite` React + TypeScript starter, then adds Biome, a React component test and project scripts. It needs network access.

## Quickstart

```sh
git init
direnv allow   # or: devenv shell
make bootstrap
make dev
```

Open http://localhost:5173. `make bootstrap` installs dependencies and creates `pnpm-lock.yaml`; commit the lockfile and the generated app. After bootstrapping, `make` lists the targets.

## Without Nix

Install Node 26 LTS and pnpm, then run `make bootstrap`, `make dev`, or `make ci`. The Makefile only wraps commands in `devenv shell --` when devenv is installed.

## Included

| | |
|---|---|
| React + TypeScript + Vite | Current official `create-vite` React TypeScript scaffold with HMR; `make dev`, `make build`, `make preview` |
| Biome | Lint, format and sorted imports; `make lint`, `make fmt` |
| Vitest + React Testing Library | Tests the generated counter in jsdom; changes to the upstream starter surface in the canary |
| devenv | Node 26 LTS and pnpm, plus Biome and Nix formatting hooks |

`make ci` runs install, lint, typecheck, tests and production build.

## Layout

- `src/`: generated React app and a test for its counter interaction
- `scripts/bootstrap.mjs`: scaffolds the latest `create-vite` and patches in this template's layers
- `vite.config.ts`, `tsconfig*.json`: generated Vite and TypeScript configuration

## Make it yours

Replace the starter page, edit `AGENTS.md` to describe your project, and remove this section. Git hooks format and lint on commit once you have entered the shell in a git repo.
