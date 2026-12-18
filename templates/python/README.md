# Python

Python 3.12 in a venv, managed by [devenv](https://devenv.sh).

## Quickstart

```sh
direnv allow   # or: devenv shell
make           # lists the targets
```

First run creates `devenv.lock`; commit it so everyone gets the same versions. Without direnv or make, `devenv shell` and the underlying commands work the same.

## Included

| | |
|---|---|
| Python 3.12 | venv with `pip` and `uv`; dependencies go in `requirements.txt` |
| ruff | lint, format and sorted imports (rules `E`, `F`, `I`, `B`, `UP` in `pyproject.toml`) |
| ty | type checker (`make typecheck`) |
| pytest | tests (`make test`; `make test ARGS="-k name"` for one) |

`make ci` runs lint, typecheck and tests; `make fmt` fixes and formats.

## Layout

- `hello.py`, `test_hello.py`: placeholder code and test
- `pyproject.toml`: ruff and pytest settings
- `devenv.nix`: the toolchain. Change the Python version with `package = pkgs.python312;`

## Make it yours

Replace the hello-world code, edit `AGENTS.md` (project description and conventions for AI agents), and delete this section. Git hooks (devenv `git-hooks`) format and lint on commit once you have entered the shell in a git repo; `.github/workflows/ci.yml` runs `make ci`.
