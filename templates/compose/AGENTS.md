# AGENTS.md

## What this project is

A language-neutral Docker Compose deployment template for an existing containerized service.

## Environment and commands

Docker Compose v2.20 or later is required. Nix/devenv is optional and supplies the CLI for development; without it, install the tools listed in README "Without devenv". Use `make DEVENV=0 <target>` to bypass devenv. Git hooks come from devenv `git-hooks`; without devenv there are none, so run `make ci` before pushing. Install what the project needs inside the project, never system- or user-wide: add command-line tools to `packages` in `devenv.nix`, not with `brew install`, `apt`, `npm install -g`, `pip install --user` or `cargo install`. Run `make check` for daemon-free JSON configuration validation, `make test` for an isolated runtime smoke test where Docker is available, and `REQUIRE_DOCKER=1 make test-runtime` when runtime coverage is mandatory.

## Conventions

Keep services unprivileged, avoid host networking and broad host mounts, bind privately by default, pin image versions, document environment values, and preserve named volumes during ordinary cleanup. Runtime tests must pass explicit Compose files, projects and environment files and use isolated resources. Keep Make targets thin. Commit messages follow Conventional Commits (`feat:`, `fix:`, `docs:`, `chore:`, ...): devenv's commit-msg hook checks each one, `make commit-check` checks a range, and CI runs it on pushed commits.

## Boundaries

Do not commit `.env` or secrets. Runtime tests must use their own unique Compose project and clean up only their own resources. Never deploy to production hosts or alter unrelated container services.
