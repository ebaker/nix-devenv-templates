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

Install stable Rust with the `clippy` and `rustfmt` components using rustup. Make runs the same Cargo commands directly from `PATH` when devenv is not installed.
