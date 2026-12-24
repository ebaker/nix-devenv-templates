# AGENTS.md

Instructions for AI coding agents (Claude Code, opencode, Codex, ...). `CLAUDE.md` just points here, so keep one copy.

## What this project is

<!-- One or two sentences: what it does and who it is for. -->

A reusable Nix flake with a package, a NixOS service module and a Home Manager module. It packages software with Nix, so unlike most projects it has no path without Nix.

## Environment

- [devenv](https://devenv.sh) provides the Nix formatting and static analysis tools: run `devenv shell` or let direnv load it.
- A fresh copy needs `git init` before `nix flake init`, then `make init` to create `flake.lock` and `devenv.lock`; commit both. Builds and CI never update them: run `make init` deliberately to update inputs, and review the lockfile diff.
- Install what the project needs inside the project, never system- or user-wide: add command-line tools to `packages` in `devenv.nix`, not with `brew install`, `apt`, `npm install -g`, `pip install --user` or `cargo install`.
- `make` lists the targets. They are thin wrappers around `nix` commands; behavior lives in the Nix files.

## Commands

- Build: `make build` (the example package; `nix run .#hello` runs it)
- Test: `make test` (builds and runs the package and the fast module checks)
- Evaluate: `make check` (`nix flake check` without building, all systems)
- Lint: `make lint` (nixfmt check, statix, deadnix); format: `make format`
- CI: `make ci` (lint, check, test); clean: `make clean`
- VM test: `make test-vm` (x86_64-linux NixOS VM integration test, not part of `make ci`)

## Conventions

- Commit messages follow Conventional Commits (`feat:`, `fix:`, `docs:`, `test:`, `chore:`, ...). devenv's commit-msg hook checks each one; `make commit-check` checks a range, and CI runs it on pushed commits.
- Keep one package definition (`package/default.nix`) shared by the package and module outputs.
- Package and Home Manager outputs target x86_64-linux, aarch64-linux and aarch64-darwin. NixOS module checks run only on Linux; the VM test is x86_64-linux only. Home Manager checks mock the minimal Home Manager option surface and do not replace integration testing against Home Manager.
- Match the surrounding code: naming, comment density, idiom. Prefer small, reviewable changes.
- Run `make ci` before saying something works, and `make test-vm` too when changing the NixOS service. Git hooks come from devenv `git-hooks` and format and lint on commit.

## Boundaries

- Never commit secrets or generated `result` links. Do not put secrets in Nix expressions: they end up world-readable in the Nix store.
- Ask before: deleting files you did not create, rewriting git history, pushing, adding dependencies or flake inputs, or updating lockfiles.
- Report failures with the real output. Do not claim success for steps you skipped.
