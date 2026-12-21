# Python

Python 3.15 in a venv, managed by [devenv](https://devenv.sh).

## Quickstart

```sh
direnv allow   # or: devenv shell
make           # lists the targets
```

First run creates `devenv.lock`; commit it so everyone gets the same versions. Without direnv or make, `devenv shell` and the underlying commands work the same.

## Without Nix

Everything runs without Nix or devenv when the tools are on your `PATH`: `make` only wraps commands in `devenv shell --` if devenv is installed.

Install Python 3.15, `ruff` and `ty` (for example `uv tool install ruff ty`), then `python -m venv .venv && . .venv/bin/activate && pip install -r requirements.txt`. After that `make test`, `make lint`, `make typecheck` and `make ci` run with the tools on your `PATH`.

## Included

| | |
|---|---|
| Python 3.15 | venv with `pip` and `uv`; dependencies go in `requirements.txt` |
| ruff | lint, format and sorted imports (rules `E`, `F`, `I`, `B`, `UP` in `pyproject.toml`) |
| ty | type checker (`make typecheck`) |
| pytest | tests (`make test`; `make test ARGS="-k name"` for one) |

`make ci` runs lint, typecheck and tests; `make fmt` fixes and formats.

## Layout

- `hello.py`, `test_hello.py`: placeholder code and test
- `pyproject.toml`: ruff and pytest settings
- `devenv.nix`: the toolchain. Change the Python version with `package = the `package` attribute;`

## Make it yours

Replace the hello-world code, edit `AGENTS.md` (project description and conventions for AI agents), and delete this section. Git hooks (devenv `git-hooks`) format and lint on commit once you have entered the shell in a git repo; `.github/workflows/ci.yml` runs `make ci`.
