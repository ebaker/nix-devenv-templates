# AGENTS.md

## What this project is

A reusable Nix flake with a package, a NixOS service module and a Home Manager module.

## Environment and commands

In an empty project directory, run `git init` before `nix flake init`, then `make init` and commit `flake.lock` and `devenv.lock`. Use `devenv shell` (or direnv) for Nix formatting and static tools. `make` lists targets. Run `make ci` for fast checks; `make test-vm` separately runs the Linux VM integration test. Install what the project needs inside the project, never system- or user-wide: add command-line tools to `packages` in `devenv.nix`, not with `brew install`, `apt`, `npm install -g`, `pip install --user` or `cargo install`.

## Conventions

Keep one package definition shared between package and module outputs. Package and Home Manager outputs target x86_64-linux, aarch64-linux and aarch64-darwin. NixOS module checks run only on Linux; the VM test is x86_64-linux only. Home Manager checks mock the minimal Home Manager option surface and do not replace integration testing against Home Manager. Keep Make targets thin and implement behavior in Nix files. Commit messages follow Conventional Commits (`feat:`, `fix:`, `docs:`, `chore:`, ...): devenv's commit-msg hook checks each one, `make commit-check` checks a range, and CI runs it on pushed commits.

## Boundaries

Generated projects must commit `flake.lock` and `devenv.lock`. Do not commit generated `result` links or secrets. Never push or rewrite history without authorization.
