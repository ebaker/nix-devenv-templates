# Rust

A Rust binary crate using the nixpkgs toolchain through [devenv](https://devenv.sh).

## Start

```sh
git init
nix flake init -t github:ebaker/nix-devenv-templates#rust
direnv allow   # or: devenv shell
make ci
```

Commit the generated `devenv.lock` and the included `Cargo.lock`. Keep `Cargo.lock` committed when dependencies change.

## Commands and tests

- `make run` runs the example; `make run ARGS="-- example-arg"` passes arguments.
- `make test` runs unit tests; add tests with the code in `src/`.
- `make lint` runs Clippy with warnings treated as errors.
- `make format` formats the crate; `make build` builds it.
- `make ci` checks formatting, lint, tests, and build. Unlike the other templates, `make lint` runs only Clippy, so formatting has its own `make format-check` target.

The placeholder crate is named `my-project`; rename it in `Cargo.toml` when adapting the template. `cargo lint` is an alias configured in `.cargo/config.toml`. Update `AGENTS.md` with project-specific commands and conventions.

## Without devenv

Collaborators and CI jobs without Nix install the tools themselves; Make then runs them from `PATH`, and `make ci` is the same entry point.

Install [rustup](https://rustup.rs). `rust-toolchain.toml` selects the stable channel with the `clippy` and `rustfmt` components; recent rustup versions no longer install it on first use, so install it once per checkout:

```sh
rustup toolchain install   # installs what rust-toolchain.toml names
make ci
```

Git hooks come from devenv, so without it there are none: run `make ci` before pushing. devenv uses the stable toolchain from nixpkgs and does not read `rust-toolchain.toml`; keep both on stable, or change them together.

### CI without Nix

The generated `.github/workflows/ci.yml` uses devenv. GitHub's runners include rustup, so a job without Nix runs the same steps:

```yaml
jobs:
  ci:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1
      - run: rustup toolchain install
      - run: make ci
```
