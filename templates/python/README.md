# Python

A Python 3.15 project with a virtual environment, pytest, Ruff, and ty, managed with [devenv](https://devenv.sh).

## Start

```sh
git init
nix flake init -t github:ebaker/nix-devenv-templates#python
direnv allow   # or: devenv shell
make ci
```

Commit the generated `devenv.lock`. The application dependencies are listed in `requirements.txt`.

## Commands and tests

- `make test` runs pytest. Use `make test ARGS="-k name"` to select tests.
- `make lint` checks Ruff lint and formatting; `make format` applies fixes.
- `make typecheck` runs ty; `make ci` runs lint, typecheck, and tests.
- `python hello.py` runs the example.

The starter code is in `hello.py` and `test_hello.py`. Add behavior tests alongside the code or in dedicated test modules, and update `AGENTS.md` with project-specific commands and conventions.

## Without devenv

Install Python 3.15, create and activate a virtual environment, install `requirements.txt`, and install Ruff and ty (for example, with `uv tool install ruff ty`). Make then runs the same commands directly from `PATH` when devenv is unavailable or disabled.

The Python version is selected in `devenv.nix` under `languages.python.package`.
