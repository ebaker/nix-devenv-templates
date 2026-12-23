# Python

A Python 3.15 project with a [uv](https://docs.astral.sh/uv/)-managed virtual environment, pytest, Ruff, and ty, managed with [devenv](https://devenv.sh).

## Start

```sh
git init
nix flake init -t github:ebaker/nix-devenv-templates#python
direnv allow   # or: devenv shell
make ci
```

Commit the generated `devenv.lock`. Nix provides Python; uv installs the packages listed in `pyproject.toml` from the committed `uv.lock` each time the shell starts.

## Dependencies

- `uv add <pkg>` adds a runtime dependency; `uv add --dev <pkg>` adds a development tool to the `dev` group.
- After editing `pyproject.toml` by hand, run `uv lock` (or `make lock`).
- Commit `pyproject.toml` and `uv.lock` together. `make ci` starts with `uv lock --check` and fails if the lock is stale. Locally, entering the shell re-locks a stale `uv.lock`, so the change shows up in `git status`; CI sets `UV_LOCKED=1` so it fails instead.

## Commands and tests

- `make test` runs pytest. Use `make test ARGS="-k name"` to select tests.
- `make lint` checks Ruff lint and formatting; `make format` applies fixes.
- `make typecheck` runs ty; `make ci` runs the lock check, lint, typecheck, and tests.
- `python hello.py` runs the example.

The starter code is in `hello.py` and `test_hello.py`. Add behavior tests alongside the code or in dedicated test modules, and update `AGENTS.md` with project-specific commands and conventions.

## Without devenv

Install Python 3.15 and uv, then run `uv sync --locked` to create `.venv` from the lock. Install Ruff and ty (for example, with `uv tool install ruff ty`), activate the environment with `. .venv/bin/activate`, and run the same Make targets. Make runs the commands directly from `PATH` when devenv is not installed.

The Python version is selected in `devenv.nix` under `languages.python.package`.
