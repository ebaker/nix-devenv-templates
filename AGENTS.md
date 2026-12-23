# AGENTS.md

Instructions for AI coding agents working on this repo (the templates themselves). `CLAUDE.md` points here.

## What this repo is

[devenv](https://devenv.sh) project templates, used with `nix flake init -t`. Templates live in `templates/<name>/` and are registered in `flake.nix`. See `README.md`.

## Commands

- `make lint`: `nix fmt -- --ci`, statix, deadnix, actionlint, ShellCheck (`tests/*.sh`, `templates/*/scripts/*.sh`), and `tests/registry.sh`, which checks that `flake.nix`, the `check.yml` test matrix and `tests/flake-init.sh` list the same templates as the root `Makefile`
- `make format`: format the Nix files (`nixfmt-tree`)
- `make check`: evaluate every template (`devenv info`, builds nothing)
- `make test T=<name>`: run one template's real workflow in a temp copy; `make test-all` runs all. For `typescript-nextjs` and `typescript-vite` it runs `make bootstrap` first (needs network). Docker-backed steps use the context in `DOCKER_TEST_CONTEXT` (default `default`; on macOS e.g. `desktop-linux` or `colima`).
- `make test-plain T=<name>`: run a template's `make ci` without devenv, with tools from `nix shell` (see `tests/plain.sh` for the supported templates)
- `make init-test`: `nix flake init` each template and check the files. It only sees git-tracked files, so `git add` new files first.
- Without devenv installed: `DEVENV="nix run nixpkgs#devenv --" make check`

## Conventions

- Every standalone template (including `base`) has: `devenv.nix`, `devenv.yaml`, `.envrc`, `.gitignore`, `.gitattributes`, `.editorconfig`, `Makefile`, `README.md`, `AGENTS.md`, `CLAUDE.md`, and `.github/workflows/ci.yml`. Language templates include a hello-world and test; infrastructure templates include focused package/module or service validation. Add-ons use collision-safe files and focused tests on an initialized project.
- The Makefile only calls the ecosystem's own commands (`package.json` scripts, cargo aliases, the tools directly). Do not define logic in both.
- Prefer current stable tool versions available from the template's Nix input and ecosystem. Keep generated-project locks committed; note deliberate compatibility pairs such as Playwright's npm package and Nix browser driver.
- The `typescript-nextjs` and `typescript-vite` templates do not commit framework code: `make bootstrap` scaffolds it with the current `create-next-app` or `create-vite` and patches our layers on (`tests/run.sh` runs it). Every `scripts/bootstrap.mjs` must: (1) refuse to run on an already bootstrapped project; (2) never overwrite existing files; (3) remove the "not a project yet" note from the template's AGENTS.md; (4) fail loudly when a generated file changes shape; (5) honor a `CREATE_*_VERSION` override (`CREATE_NEXT_APP_VERSION`, `CREATE_VITE_VERSION`).
- `.github/workflows/nextjs-canary.yml` and `typescript-vite-canary.yml` run weekly (and by hand) against the latest `create-next-app` and `create-vite`. A red run means an upstream change broke that template's `scripts/bootstrap.mjs` or its code: fix it there. GitHub disables scheduled workflows after 60 days without repository activity.
- The repository root commits its own `flake.lock` to pin this template flake's inputs. Template directories must not ship generated `devenv.lock` or `flake.lock` files; generated projects should create and commit their own lockfiles. Commit language lockfiles such as `pnpm-lock.yaml`; do not commit `.devenv`, `node_modules` or generated build output.
- Adding a standalone template: register it in `flake.nix` (with `welcomeText`), the README table, `TEMPLATES` in the root `Makefile`, `tests/run.sh`, `tests/flake-init.sh`, and the `test` matrix in `.github/workflows/check.yml` (plus the `plain` matrix and `tests/plain.sh` when it should work without devenv). Add-ons that layer onto an existing project use unique files and focused overlay tests; list them in `ADDONS` and test them through `make test T=<name>`. Combinations of add-ons on a real host (for example the `python` template plus the Python Playwright add-on) live in `tests/overlays.sh`; list them in `OVERLAYS` and run them with `make test T=overlay-<name>`. Add-ons must not change host files; when a host needs a one-line change (such as a lint or type-check exclude), document it in the add-on's guide and apply it in the overlay test.
- Servers bind to `127.0.0.1` (or `localhost`) by default, including published Compose ports and dev servers. Wider exposure is an explicit opt-in that the template documents.
- `make down` stops services and keeps named volumes. Deleting data is a separate, clearly named target (for example `make reset`) whose help text says so.
- Keep `make ci` the common provider-independent validation entry point. Static checks must not require a container daemon; optional integration tests must use isolated resources and report when infrastructure is unavailable.
- Templates must ship already formatted: `tests/run.sh` fails if formatting changes any file.
- Verify with the commands above before saying something works. Report which host platforms and optional infrastructure were actually exercised; do not infer compatibility from evaluation alone.

## Boundaries

- Never commit secrets or personal paths, and keep the commit author on the GitHub noreply address.
- Ask before pushing, rewriting history, or adding dependencies.
