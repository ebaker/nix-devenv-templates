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

The first devenv shell creates `devenv.lock`; commit it with the project. `make ci` runs the configured hooks over all files. This starter has no application code or language test runner yet.

## Add a language

Enable the toolchain in `devenv.nix`, add its formatter and linter to `git-hooks.hooks`, and add the project's build, test, and lint commands to the Makefile. Keep those targets thin: put reusable command definitions in the language's normal project configuration. Update `AGENTS.md` with the project purpose, commands, and test locations. The Python, TypeScript, and Rust templates show complete examples.

If devenv is not installed, Make runs available commands directly from `PATH`. The base template's hooks are supplied by devenv, so its formatting and CI targets need devenv to do useful work.
