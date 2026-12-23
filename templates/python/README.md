# Python project

A Python project with a [uv](https://docs.astral.sh/uv/)-managed virtual environment, pytest, Ruff and ty, set up with [devenv](https://devenv.sh).

Created from the [`python` template](https://github.com/ebaker/nix-devenv-templates/tree/main/templates/python) in nix-devenv-templates.

## Set up from the template

> [!NOTE]
> One-time steps for whoever creates the project. Delete this section afterwards.

```sh
mkdir my-project && cd my-project
git init
nix flake init -t github:ebaker/nix-devenv-templates#python
make ci
```

1. Commit the template files together with the generated `devenv.lock`. Commit messages follow [Conventional Commits](https://www.conventionalcommits.org), for example `git commit -m "chore: initialize project from template"`.
2. Replace `hello.py` and `test_hello.py` with your code and tests, and the title and description above with your project's.
3. Update `AGENTS.md` with the project's purpose, commands and conventions.

## Requirements

[Nix and devenv](https://devenv.sh/getting-started/), and optionally [direnv](https://direnv.net). To work without Nix, see [Without devenv](#without-devenv).

## Get started

```sh
direnv allow   # or: devenv shell
make ci
```

Nix provides Python; uv installs the packages listed in `pyproject.toml` from the committed `uv.lock` each time the shell starts. `make` targets enter devenv on their own when it is installed.

## Commands

- `make test` runs pytest. Use `make test ARGS="-k name"` to select tests.
- `make lint` checks Ruff lint and formatting; `make format` applies fixes.
- `make typecheck` runs ty; `make ci` runs the lock check, lint, typecheck and tests.
- `python hello.py` runs the example.
- `make commit-check` checks that commit messages follow [Conventional Commits](https://www.conventionalcommits.org): by default the commits not yet on `origin/main`, or `RANGE=<rev-range>`. devenv's commit-msg hook checks each message as you commit, and CI checks the pushed commits.

## Dependencies

- `uv add <pkg>` adds a runtime dependency; `uv add --dev <pkg>` adds a development tool to the `dev` group.
- After editing `pyproject.toml` by hand, run `uv lock` (or `make lock`).
- Commit `pyproject.toml` and `uv.lock` together. `make ci` starts with `uv lock --check` and fails if the lock is stale. Locally, entering the shell re-locks a stale `uv.lock`, so the change shows up in `git status`; CI sets `UV_LOCKED=1` so it fails instead.

## Project layout

- `hello.py`, `test_hello.py`: the example code and its tests. Add behavior tests beside the code or in dedicated test modules.
- `pyproject.toml`, `uv.lock`: dependencies and tool settings.
- `devenv.nix`, `devenv.yaml`: the development environment and git hooks.
- `.python-version`: the Python version, for tools outside devenv.

## Without devenv

Collaborators and CI jobs without Nix install the tools themselves; Make then runs them from `PATH`, and `make ci` is the same entry point.

- Python: the version in `.python-version`, which uv reads (pyenv and mise can too).
- [uv](https://docs.astral.sh/uv/), then Ruff and ty with `uv tool install ruff` and `uv tool install ty`.

```sh
uv tool install ruff
uv tool install ty
uv sync --locked          # create .venv from uv.lock
. .venv/bin/activate
make ci
```

`uv sync` uses an installed Python of that version, or downloads one; set `UV_PYTHON_DOWNLOADS=never` to require an installed one. Git hooks come from devenv, so without it there are none: run `make ci` before pushing.

The Python version is set in `devenv.nix` (`languages.python.package`) and `.python-version`; change them together, along with `requires-python` in `pyproject.toml`.

Optional: [convco](https://github.com/convco/convco) for `make commit-check` (`cargo install convco`, Homebrew's `convco`, or a release binary). Without devenv there is no commit-msg hook, so CI's check is what enforces commit messages.

### CI without Nix

The generated `.github/workflows/ci.yml` uses devenv. A job without Nix runs the same steps with the regular installers:

1. `actions/setup-python` with `python-version-file: .python-version`.
2. `pip install uv`, then `uv tool install ruff` and `uv tool install ty`, and add `uv tool dir --bin` to `PATH`.
3. `UV_PYTHON_DOWNLOADS=never uv sync --locked`, then `. .venv/bin/activate && make ci`.
