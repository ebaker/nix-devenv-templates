# Base project

A minimal [devenv](https://devenv.sh) project with shared editor settings, Git hooks and CI, and no language yet. Start here when you want to choose and configure the toolchain yourself.

Created from the [`base` template](https://github.com/ebaker/nix-devenv-templates/tree/main/templates/base) in nix-devenv-templates.

## Set up from the template

> [!NOTE]
> One-time steps for whoever creates the project. Delete this section afterwards.

```sh
mkdir my-project && cd my-project
git init
nix flake init -t github:ebaker/nix-devenv-templates#base
direnv allow   # or: devenv shell
make           # list targets
```

1. Commit the template files together with the generated `devenv.lock`. Commit messages follow [Conventional Commits](https://www.conventionalcommits.org), for example `git commit -m "chore: initialize project from template"`.
2. [Add a language](#add-a-language), and replace the title and description above with your project's.
3. Update `AGENTS.md` with the project's purpose, commands and test locations.

## Requirements

[Nix and devenv](https://devenv.sh/getting-started/), and optionally [direnv](https://direnv.net). To work without Nix, see [Without devenv](#without-devenv).

## Get started

```sh
direnv allow   # or: devenv shell
make ci
```

This starter has no application code or checks yet: `make ci` prints a reminder until you add them. `make hooks` runs the devenv git hooks (Nix formatting, whitespace, merge markers) over all files. The generated CI workflow runs both, and checks the pushed commits' messages.

`make commit-check` checks that commit messages follow [Conventional Commits](https://www.conventionalcommits.org): by default the commits not yet on `origin/main`, or `RANGE=<rev-range>`. devenv's commit-msg hook checks each message as you commit, and CI checks the pushed commits.

## Add a language

Projects grown from this template should stay usable by collaborators and CI jobs that do not have Nix. When you add a language:

1. Enable the toolchain in `devenv.nix` (see [devenv's languages](https://devenv.sh/languages/)).
2. Put the build, lint, format and test commands in Makefile targets that call the tools directly (`$(RUN) <tool> ...`), and add them to `ci`. Replace the placeholder `format` and `ci` recipes.
3. Add the ecosystem's standard version file (`.python-version`, `.nvmrc`, `rust-toolchain.toml`, `global.json`, ...) with the version `devenv.nix` uses, and change both together.
4. Write a "Without devenv" section in this README naming the tools, the file that sets each version, and the commands to run before `make ci`.
5. Optionally enable the tool's hook in `git-hooks.hooks` too, for feedback on commit. Hooks are a devenv convenience; never make a check exist only as a hook.

The [`python`](https://github.com/ebaker/nix-devenv-templates/tree/main/templates/python), [`typescript`](https://github.com/ebaker/nix-devenv-templates/tree/main/templates/typescript) and [`rust`](https://github.com/ebaker/nix-devenv-templates/tree/main/templates/rust) templates are worked examples.

## Project layout

- `Makefile`: the project's commands; `ci` is what CI runs.
- `devenv.nix`, `devenv.yaml`: the development environment and git hooks.
- `.github/workflows/ci.yml`: CI, which runs `make ci` and `make hooks` in devenv.

## Without devenv

`make ci`, `make format` and the targets you add run their tools from `PATH` when devenv is not installed, so a collaborator or CI job installs the tools listed above and runs the same targets. `make hooks` needs devenv: git hooks come from devenv `git-hooks`, so without devenv there are none, and `make ci` is the check to run before pushing.

Optional: [convco](https://github.com/convco/convco) for `make commit-check` (`cargo install convco`, Homebrew's `convco`, or a release binary). Without devenv there is no commit-msg hook, so CI's check is what enforces commit messages.
