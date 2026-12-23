# Nix package and modules

A small flake starter for reusable Nix packages, NixOS services, and Home Manager modules. The package is defined once in `package/default.nix`; the NixOS service uses that package by default. This is not a host configuration or dotfiles framework.

## Initialize

```sh
git init
nix flake init -t github:ebaker/nix-devenv-templates#nix
make init
git add -A && git commit -m "Initialize Nix project"
direnv allow   # or: devenv shell
make ci
```

This template packages software with Nix, so unlike the other templates it needs Nix by design; there is no path without it.

Generated projects commit both `flake.lock` and `devenv.lock`. `make init` creates them; later, run it deliberately after changing inputs, review the lockfile diff, and commit the result. Normal builds and CI require the committed locks and do not update them. The template repository itself intentionally has no generated lockfiles.

## Build and use the example

```sh
make build
./result/bin/hello-nix-template
nix run
nix run .#hello
```

The package and Home Manager module declare `x86_64-linux`, `aarch64-linux`, and `aarch64-darwin` outputs. NixOS module evaluation is Linux-only. The optional VM test targets `x86_64-linux` and is not part of `make ci`. These are declared platforms; verify builds on each platform you intend to support. The current unstable nixpkgs input does not provide `x86_64-darwin`.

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

Add `inputs.example.homeManagerModules.default` to a Home Manager `modules` list, then set `programs.hello-nix-template.enable = true`. Its `package` option can also be overridden. `homeManagerModules` is a community naming convention, not a standard flake output, so `nix flake check` warns about it as an unknown output.

## Checks and adapting the example

`make ci` runs formatting, static analysis, flake evaluation, package execution, and fast module checks. The NixOS checks cover disabled, enabled, and package-override configurations. Home Manager uses `lib.evalModules` with a small mock of `home.packages`; it checks option behavior, not integration with a full Home Manager release. `make test-vm` runs the optional Linux VM integration test separately.

Replace `package/default.nix` with your executable derivation and update the module behavior and checks to match. Keep a single package definition so package and module outputs stay aligned. The module defaults to this flake's package; use its `package` option if a consumer needs a build from its own nixpkgs revision.
