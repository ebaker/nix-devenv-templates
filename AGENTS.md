# AGENTS.md

Instructions for AI coding agents working on this repo (the templates themselves). `CLAUDE.md` points here.

## What this repo is

[devenv](https://devenv.sh) project templates, used with `nix flake init -t`. Templates live in `templates/<name>/` and are registered in `flake.nix`. See `README.md`.

## Commands

- `make lint`: `nix fmt -- --ci`, statix, deadnix, actionlint
- `make fmt`: format the Nix files (`nixfmt-tree`)
- `make check`: evaluate every template (`devenv info`, builds nothing)
- `make test T=<name>`: run one template's real workflow in a temp copy; `make test-all` runs all
- `make init-test`: `nix flake init` each template and check the files. It only sees git-tracked files, so `git add` new files first.
- Without devenv installed: `DEVENV="nix run nixpkgs#devenv --" make check`

## Conventions

- Every standalone template (including `base`) has: `devenv.nix`, `devenv.yaml`, `.envrc`, `.gitignore`, `.gitattributes`, `.editorconfig`, `Makefile`, `README.md`, `AGENTS.md`, `CLAUDE.md`, and `.github/workflows/ci.yml`. Language templates include a hello-world and test; infrastructure templates include focused package/module or service validation. Add-ons use collision-safe files and focused tests on an initialized project.
- The Makefile only calls the ecosystem's own commands (`package.json` scripts, cargo aliases, the tools directly). Do not define logic in both.
- The `nextjs` template does not commit Next.js code: `make bootstrap` scaffolds it with the current `create-next-app` and patches our layers on (`tests/run.sh` runs it). Keep the patches in `templates/nextjs/scripts/bootstrap.mjs` failing loudly when a generated file changes shape.
- `.github/workflows/nextjs-canary.yml` runs weekly (and by hand) against the latest `create-next-app`. A red run means a Next.js change broke `scripts/bootstrap.mjs` or the code in `templates/nextjs`: fix it there. GitHub disables scheduled workflows after 60 days without repository activity.
- Templates ship without lockfiles. Do not commit `devenv.lock`, `.devenv`, `node_modules` or generated output.
- Adding a standalone template: register it in `flake.nix` (with `welcomeText`), the README table, `TEMPLATES` in the root `Makefile`, `tests/run.sh` and `tests/flake-init.sh`. Add-ons that layer onto an existing project use unique files and focused overlay tests; list them in `ADDONS` and test them through `make test T=<name>`.
- Keep `make ci` the common provider-independent validation entry point. Static checks must not require a container daemon; optional integration tests must use isolated resources and report when infrastructure is unavailable.
- Templates must ship already formatted: `tests/run.sh` fails if formatting changes any file.
- Verify with the commands above before saying something works. Linux is not yet tested locally; say so rather than assuming.

## Boundaries

- Never commit secrets or personal paths, and keep the commit author on the GitHub noreply address.
- Ask before pushing, rewriting history, or adding dependencies.
