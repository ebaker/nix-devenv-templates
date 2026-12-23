# Base project

A minimal [devenv](https://devenv.sh) project with shared editor settings, Git hooks, and CI. Start here when you want to choose and configure the language toolchain yourself.

## Start

Initialize an empty directory with this template, then enter the environment:

```sh
git init
nix flake init -t github:ebaker/nix-devenv-templates#base
direnv allow   # or: devenv shell
make           # list targets
```

The first devenv shell creates `devenv.lock`; commit it with the project. This starter has no application code or checks yet: `make ci` prints a reminder until you add them, and `make hooks` runs the devenv git hooks (Nix formatting, whitespace, merge markers) over all files. The generated CI workflow runs both.

## Add a language

Projects grown from this template should stay usable by collaborators and CI jobs that do not have Nix. When you add a language:

1. Enable the toolchain in `devenv.nix` (see [devenv's languages](https://devenv.sh/languages/)).
2. Put the build, lint, format and test commands in Makefile targets that call the tools directly (`$(RUN) <tool> ...`), and add them to `ci`. Replace the placeholder `format` and `ci` recipes.
3. Add the ecosystem's standard version file (`.python-version`, `.nvmrc`, `rust-toolchain.toml`, `global.json`, ...) with the version `devenv.nix` uses, and change both together.
4. Write a "Without devenv" section in this README listing the tools and versions a collaborator installs, and the commands to run before `make ci`.
5. Optionally enable the tool's hook in `git-hooks.hooks` too, for feedback on commit. Hooks are a devenv convenience; never make a check exist only as a hook.

Update `AGENTS.md` with the project purpose, commands, and test locations. The `python`, `typescript` and `rust` templates are worked examples.

## Without devenv

`make ci`, `make format` and the targets you add run their tools from `PATH` when devenv is not installed, so a collaborator or CI job installs the tools listed above and runs the same targets. `make hooks` needs devenv: git hooks come from devenv `git-hooks`, so without devenv there are none, and `make ci` is the check to run before pushing.
