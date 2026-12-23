# Nix package and modules

A small flake starter for a reusable Nix package, NixOS service and Home Manager module. The package is defined once in `package/default.nix`; the NixOS service uses that package by default. This is not a host configuration or dotfiles framework.

Created from the [`nix` template](https://github.com/ebaker/nix-devenv-templates/tree/main/templates/nix) in nix-devenv-templates.

## Set up from the template

> [!NOTE]
> One-time steps for whoever creates the project. Delete this section afterwards.

```sh
mkdir my-package && cd my-package
git init
nix flake init -t github:ebaker/nix-devenv-templates#nix
make init
git add -A && git commit -m "chore: initialize project from template"
make ci
```

1. `make init` creates `flake.lock` and `devenv.lock`; the commit above includes both. Commit messages follow [Conventional Commits](https://www.conventionalcommits.org).
2. Replace the example package and modules (see [Adapt the example](#adapt-the-example)), and the title and description above with your project's.
3. Update `AGENTS.md` with the project's purpose and conventions.

## Requirements

Nix with flakes, and [devenv](https://devenv.sh/getting-started/) for the development shell; [direnv](https://direnv.net) is optional. This project packages software with Nix, so unlike most projects from these templates it has no path without Nix.

## Get started

```sh
direnv allow   # or: devenv shell
make ci
```

Builds and CI require the committed lockfiles and do not update them. To update inputs, run `make init` deliberately, review the lockfile diff, and commit the result.

## Commands

- `make build` builds the example package; `./result/bin/hello-nix-template`, `nix run` and `nix run .#hello` run it.
- `make lint` checks Nix formatting and static analysis; `make format` formats.
- `make check` evaluates the flake outputs and module checks; `make test` builds and runs the package and fast module checks.
- `make ci` runs formatting, static analysis, flake evaluation, package execution and the fast module checks.
- `make test-vm` runs the optional Linux NixOS VM integration test, which is not part of `make ci`.
- `make commit-check` checks that commit messages follow [Conventional Commits](https://www.conventionalcommits.org): by default the commits not yet on `origin/main`, or `RANGE=<rev-range>`. devenv's commit-msg hook checks each message as you commit, and CI checks the pushed commits.

The NixOS checks cover disabled, enabled and package-override configurations. Home Manager uses `lib.evalModules` with a small mock of `home.packages`; it checks option behavior, not integration with a full Home Manager release.

## Project layout

- `package/default.nix`: the package, defined once.
- `modules/nixos/default.nix`: the NixOS service module.
- `modules/home-manager/default.nix`: the Home Manager module.
- `tests/vm.nix`: the optional NixOS VM test.
- `flake.nix`, `flake.lock`: the flake outputs and pinned inputs.
- `devenv.nix`, `devenv.yaml`: the development environment and git hooks.

## Consume the package

Add the project as a flake input and select its package output:

```nix
{
  inputs.example.url = "github:YOUR-ORG/YOUR-REPO";
  outputs = { example, ... }: {
    packages.x86_64-linux.default = example.packages.x86_64-linux.hello;
  };
}
```

Consumers can run `nix build .#hello` or `nix run .#hello`. The default output is also available through `nix build` and `nix run`.

## Import the modules

Add `inputs.example.nixosModules.default` to a NixOS configuration's `modules` list, then set `services.hello-nix-template.enable = true`. The service is opt-in, runs as a dynamic unprivileged user, and uses a read-only system view with no extra capabilities. Its `package` option can override the default package.

Add `inputs.example.homeManagerModules.default` to a Home Manager `modules` list, then set `programs.hello-nix-template.enable = true`. Its `package` option can also be overridden.

## Adapt the example

Replace `package/default.nix` with your executable derivation and update the module behavior and checks to match. Keep a single package definition so package and module outputs stay aligned. The module defaults to this flake's package; use its `package` option if a consumer needs a build from its own nixpkgs revision.

## Notes

- The package and Home Manager module declare `x86_64-linux`, `aarch64-linux` and `aarch64-darwin` outputs; NixOS module evaluation is Linux-only, and the VM test targets `x86_64-linux`. These are declared platforms: verify builds on each platform you intend to support. The unstable nixpkgs input does not provide `x86_64-darwin`.
- `homeManagerModules` is a community naming convention, not a standard flake output, so `nix flake check` warns about it as an unknown output.
