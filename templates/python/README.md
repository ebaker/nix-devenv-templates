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

Collaborators and CI jobs without Nix install the tools themselves; Make then runs them from `PATH`, and `make ci` is the same entry point.

- Python 3.15: `.python-version` names it, and uv reads it (pyenv and mise can too).
- [uv](https://docs.astral.sh/uv/), then Ruff and ty with `uv tool install ruff ty`.

```sh
uv tool install ruff ty
uv sync --locked          # create .venv from uv.lock
. .venv/bin/activate
make ci
```

`uv sync` uses an installed Python 3.15, or downloads one; set `UV_PYTHON_DOWNLOADS=never` to require an installed one. Git hooks come from devenv, so without it there are none: run `make ci` before pushing.

The Python version is set in `devenv.nix` (`languages.python.package`) and `.python-version`; change them together, along with `requires-python` in `pyproject.toml`.

### CI without Nix

The generated `.github/workflows/ci.yml` uses devenv. A job with the regular installers instead runs the same steps:

```yaml
jobs:
  ci:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1
      - uses: actions/setup-python@6d4fd22b20465ccc0f7354476588e8df7c9ca0e0 # v7.1.0
        with:
          python-version-file: .python-version
      - run: pip install uv
      - run: uv tool install ruff ty && uv tool dir --bin >> "$GITHUB_PATH"
      - run: UV_PYTHON_DOWNLOADS=never uv sync --locked
      - run: . .venv/bin/activate && make ci
```
