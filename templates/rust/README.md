# Rust

A Rust binary crate using the toolchain from nixpkgs, managed by [devenv](https://devenv.sh).

## Quickstart

```sh
direnv allow   # or: devenv shell
make           # lists the targets
```

First run creates `devenv.lock`; commit it so everyone gets the same versions. The template includes `Cargo.lock` for its binary crate; keep it committed when adding or updating dependencies. Without direnv or make, `devenv shell` and the underlying commands work the same.

## Without Nix

Everything runs without Nix or devenv when the tools are on your `PATH`: `make` only wraps commands in `devenv shell --` if devenv is installed.

Install Rust with `rustup` (stable, with the `clippy` and `rustfmt` components). `make` then runs plain `cargo` commands; `cargo lint` is an alias in `.cargo/config.toml`.

## Included

| | |
|---|---|
| rustc, cargo | from nixpkgs; the version is pinned by `devenv.lock` |
| clippy | `cargo lint` is an alias for clippy with warnings as errors (`.cargo/config.toml`); `make ci` also checks `cargo fmt` |
| rustfmt, rust-analyzer | `make fmt`; editor support |

`make ci` runs the format check, lint, test and build.

## Layout

- `Cargo.toml`, `src/main.rs`: placeholder crate (rename `my-project`) with one unit test
- `devenv.nix`: the toolchain and git hooks

## Make it yours

Replace the hello-world code, edit `AGENTS.md` (project description and conventions for AI agents), and delete this section. Git hooks (devenv `git-hooks`) format and lint on commit once you have entered the shell in a git repo; `.github/workflows/ci.yml` runs `make ci`.
