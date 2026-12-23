# AGENTS.md

Instructions for AI coding agents working on this repo (the templates themselves). `CLAUDE.md` points here.

## What this repo is

[devenv](https://devenv.sh) project templates, used with `nix flake init -t`. Templates live in `templates/<name>/` and are registered in `flake.nix`. See `README.md`.

## Commands

- `make lint`: `nix fmt -- --ci`, statix, deadnix, actionlint, ShellCheck (`tests/*.sh`, `templates/*/scripts/*.sh`), `tests/registry.sh`, which checks that `flake.nix`, the `check.yml` test and `plain` matrices, `tests/plain.sh` and `tests/flake-init.sh` list the same templates as the root `Makefile`, and `tests/versions.sh`, which checks that tool versions agree between `devenv.nix`, the version files and the other places that name them
- `make format`: format the Nix files (`nixfmt-tree`)
- `make check`: evaluate every template (`devenv info`, builds nothing)
- `make test T=<name>`: run one template's real workflow in a temp copy; `make test-all` runs all. For `typescript-nextjs` and `typescript-vite` it runs `make bootstrap` first (needs network). Docker-backed steps use the context in `DOCKER_TEST_CONTEXT` (default `default`; on macOS e.g. `desktop-linux` or `colima`).
- `make test-plain T=<name>`: run a template's `make ci` without devenv, with tools from `nix shell` standing in for a system install (every standalone template except `nix`)
- `make init-test`: `nix flake init` each template and check the files. It only sees git-tracked files, so `git add` new files first.
- `make hooks`: install this repo's commit-msg hook (convco). `make commit-check`: check commit messages, by default `origin/main..HEAD` (`RANGE=<rev-range>`); the `lint` job in `check.yml` runs it on pushed commits.
- Without devenv installed: `DEVENV="nix run nixpkgs#devenv --" make check`

## Conventions

- Commit messages follow Conventional Commits: `type(scope): subject`, with the template or add-on name as the scope when a change touches one (`feat(godot-dotnet): ...`), and `!` for a breaking change such as renaming a template. Every standalone template enables devenv's `convco` hook in `devenv.nix`, has a `commit-check` Makefile target, runs it in `ci.yml`, and documents it in its README and `AGENTS.md`. Test commits in `tests/` that keep hooks enabled use conventional messages too. Do not enter devenv inside `templates/<name>` directly: it installs that template's git hooks into this repository's `.git`. Use `make test` or a temp copy.
- Every standalone template (including `base`) has: `devenv.nix`, `devenv.yaml`, `.envrc`, `.gitignore`, `.gitattributes`, `.editorconfig`, `Makefile`, `README.md`, `AGENTS.md`, `CLAUDE.md`, and `.github/workflows/ci.yml`. Language templates include a hello-world and test; infrastructure templates include focused package/module or service validation. Add-ons use collision-safe files and focused tests on an initialized project.
- Generated projects work without Nix: every standalone template except `nix` (Nix packaging by design) must pass `make ci` without devenv, using system-installed tools. Each one has a case in `tests/plain.sh` and an entry in the `plain` matrix of `check.yml` (or, where Nix's tools cannot stand in for a system install, as for `godot-dotnet`, in the `native` matrix, which uses the regular installers), and its README has a "Without devenv" section naming the tools, the file that sets each version, and the commands to run. `make ci` calls the tools directly; git hooks are a devenv convenience, never the only place a check runs.
- Tool versions live in `devenv.nix` and in the ecosystem's version file (`.python-version`, `.nvmrc`, `rust-toolchain.toml`, `global.json`); change them together. `tests/versions.sh` (in `make lint`) fails when they disagree.
- The Makefile only calls the ecosystem's own commands (`package.json` scripts, cargo aliases, the tools directly). Do not define logic in both.
- Prefer current stable tool versions available from the template's Nix input and ecosystem. Keep generated-project locks committed; note deliberate compatibility pairs such as Playwright's npm package and Nix browser driver.
- The `typescript-nextjs` and `typescript-vite` templates do not commit framework code: `make bootstrap` scaffolds it with the current `create-next-app` or `create-vite` and patches our layers on (`tests/run.sh` runs it). Every `scripts/bootstrap.mjs` must: (1) refuse to run on an already bootstrapped project; (2) never overwrite existing files; (3) remove the "not a project yet" note from the template's AGENTS.md; (4) fail loudly when a generated file changes shape; (5) honor a `CREATE_*_VERSION` override (`CREATE_NEXT_APP_VERSION`, `CREATE_VITE_VERSION`).
- `.github/workflows/nextjs-canary.yml` and `typescript-vite-canary.yml` run weekly (and by hand) against the latest `create-next-app` and `create-vite`. A red run means an upstream change broke that template's `scripts/bootstrap.mjs` or its code: fix it there. GitHub disables scheduled workflows after 60 days without repository activity.
- The repository root commits its own `flake.lock` to pin this template flake's inputs. Template directories must not ship generated `devenv.lock` or `flake.lock` files; generated projects should create and commit their own lockfiles. Commit language lockfiles such as `pnpm-lock.yaml`; do not commit `.devenv`, `node_modules` or generated build output.
- Adding a standalone template: register it in `flake.nix` (with `welcomeText`), the README table, `TEMPLATES` in the root `Makefile`, `tests/run.sh`, `tests/flake-init.sh`, the `test` matrix in `.github/workflows/check.yml`, and `tests/plain.sh` plus the `plain` matrix (required for every standalone template; `nix` is the one exception). Add-ons that layer onto an existing project use unique files and focused overlay tests; list them in `ADDONS` and test them through `make test T=<name>`. Combinations of add-ons on a real host (for example the `python` template plus the Python Playwright add-on) live in `tests/overlays.sh`; list them in `OVERLAYS` and run them with `make test T=overlay-<name>`. Add-ons must not change host files; when a host needs a one-line change (such as a lint or type-check exclude), document it in the add-on's guide and apply it in the overlay test.
- Servers bind to `127.0.0.1` (or `localhost`) by default, including published Compose ports and dev servers. Wider exposure is an explicit opt-in that the template documents.
- `make down` stops services and keeps named volumes. Deleting data is a separate, clearly named target (for example `make reset`) whose help text says so.
- Keep `make ci` the common provider-independent validation entry point. Static checks must not require a container daemon; optional integration tests must use isolated resources and report when infrastructure is unavailable.
- READMEs and `AGENTS.md` files name the file that sets a version (`.python-version`, `.nvmrc`, `devenv.nix`, ...), not the version number, so a version bump touches only `devenv.nix`, the version files and the places `tests/versions.sh` checks. Stable minimums (such as Compose v2.20+ or pnpm 11+) are fine. The same goes for `flake.nix` template descriptions. Do not put pinned action SHAs in Markdown; describe the steps instead.
- A template README becomes the generated project's README, so write it for that project: a "Created from the `<name>` template" link back to this repository, a one-time "Set up from the template" section marked for deletion, then Requirements, Get started, Commands, Project layout, Without devenv and any Notes. Do not refer to sibling templates by relative path or to this repository's tests and workflows; link sibling templates by URL. Add-on guides get the same provenance line and a "Without devenv" section. The root README stays short: maintainer detail belongs here.
- Templates must ship already formatted: `tests/run.sh` fails if formatting changes any file.
- Verify with the commands above before saying something works. Report which host platforms and optional infrastructure were actually exercised; do not infer compatibility from evaluation alone.

## Boundaries

- Never commit secrets or personal paths, and keep the commit author on the GitHub noreply address.
- Ask before pushing, rewriting history, or adding dependencies.
