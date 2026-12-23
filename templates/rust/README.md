# Rust project

A Rust binary crate with Clippy and rustfmt, using the nixpkgs stable toolchain through [devenv](https://devenv.sh).

Created from the [`rust` template](https://github.com/ebaker/nix-devenv-templates/tree/main/templates/rust) in nix-devenv-templates.

## Set up from the template

> [!NOTE]
> One-time steps for whoever creates the project. Delete this section afterwards.

```sh
mkdir my-project && cd my-project
git init
nix flake init -t github:ebaker/nix-devenv-templates#rust
make ci
```

1. Commit the template files, including `Cargo.lock`, together with the generated `devenv.lock`.
2. Rename the placeholder crate `my-project` in `Cargo.toml`, replace `src/main.rs`, and replace the title and description above with your project's.
3. Update `AGENTS.md` with the project's purpose, commands and conventions.

## Requirements

[Nix and devenv](https://devenv.sh/getting-started/), and optionally [direnv](https://direnv.net). To work without Nix, see [Without devenv](#without-devenv).

## Get started

```sh
direnv allow   # or: devenv shell
make ci
```

`make` targets enter devenv on their own when it is installed. Keep `Cargo.lock` committed when dependencies change.

## Commands

- `make run` runs the program; `make run ARGS="-- example-arg"` passes arguments.
- `make test` runs unit tests; add tests with the code in `src/`.
- `make lint` runs Clippy with warnings treated as errors. Formatting has its own targets: `make format` applies it and `make format-check` checks it.
- `make build` builds the crate.
- `make ci` checks formatting, lint, tests and build.

`cargo lint` is an alias configured in `.cargo/config.toml`.

## Project layout

- `src/main.rs`: the program and its unit tests.
- `Cargo.toml`, `Cargo.lock`: the crate and its locked dependencies.
- `.cargo/config.toml`: cargo aliases.
- `devenv.nix`, `devenv.yaml`: the development environment and git hooks.
- `rust-toolchain.toml`: the toolchain channel and components, for rustup outside devenv.

## Without devenv

Collaborators and CI jobs without Nix install the tools themselves; Make then runs them from `PATH`, and `make ci` is the same entry point.

Install [rustup](https://rustup.rs). `rust-toolchain.toml` selects the stable channel with the `clippy` and `rustfmt` components; recent rustup versions no longer install it on first use, so install it once per checkout:

```sh
rustup toolchain install   # installs what rust-toolchain.toml names
make ci
```

Git hooks come from devenv, so without it there are none: run `make ci` before pushing. devenv uses the stable toolchain from nixpkgs and does not read `rust-toolchain.toml`; keep both on stable, or change them together.

### CI without Nix

The generated `.github/workflows/ci.yml` uses devenv. GitHub's runners include rustup, so a job without Nix checks out the code and runs `rustup toolchain install`, then `make ci`.
