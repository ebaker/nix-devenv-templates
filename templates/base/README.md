# Base

A bare [devenv](https://devenv.sh) project: no language, just the shared setup (git hooks, CI, `.editorconfig`, `.gitignore`, `AGENTS.md`). Use it when none of the language templates fit, then add your language to `devenv.nix`.

## Quickstart

```sh
direnv allow   # or: devenv shell
make           # lists the targets
```

First run creates `devenv.lock`; commit it so everyone gets the same versions.

## Included

| | |
|---|---|
| Git hooks | `nixfmt`, end-of-file fixer, trailing-whitespace trimmer and merge-conflict check run on commit; `make ci` runs them on every file |
| CI | `.github/workflows/ci.yml` runs `make ci` |
| `.editorconfig`, `.gitattributes`, `.gitignore` | LF endings, UTF-8, and OS, editor and Nix ignores |

## Make it yours

Enable your language in `devenv.nix` (see the [language list](https://devenv.sh/languages/)), add its formatter and linter to `git-hooks.hooks`, add `build`, `test` and `lint` targets to the `Makefile`, and fill in `AGENTS.md`. For worked examples, see the `python`, `typescript`, `rust` and `godot-dotnet` templates in the same repo.
