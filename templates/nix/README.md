# Nix package and modules

A small flake starter for reusable packages, NixOS services and Home Manager modules. It is not a host configuration or dotfiles framework. The example package is defined once in `package/default.nix`; the NixOS service reuses that flake package by default.

## Initialize and work

```sh
nix flake init -t github:ebaker/nix-devenv-templates#nix
git init
make init      # creates flake.lock and devenv.lock
git add -A && git commit -m "Initialize Nix project"
direnv allow   # or: devenv shell
make ci
make build
./result/bin/hello-nix-template
```

Generated projects must commit both lockfiles. Normal builds and CI require them and use their pinned inputs without updating them. Run `make init` deliberately after changing inputs, review the lockfile changes, and commit them. The template repository itself intentionally has no lockfiles.

The package and Home Manager module target `x86_64-linux`, `aarch64-linux`, and `aarch64-darwin`. NixOS module evaluation is Linux-only. Nixpkgs unstable has dropped `x86_64-darwin`; an Intel Mac project must pin an older supported nixpkgs release and add that system to its flake. The optional VM integration test is supported on `x86_64-linux`; it is not part of `make ci`. These platform claims describe the declared outputs; run the package workflow on each platform before treating it as verified on your machine.

## Consume the package

```nix
{
  inputs.example.url = "github:YOUR-ORG/YOUR-REPO";
  outputs = { nixpkgs, example, ... }: {
    packages.x86_64-linux.default = example.packages.x86_64-linux.hello;
  };
}
```

Build the default or named output with `nix build` or `nix build .#hello`; run either with `nix run` or `nix run .#hello`.

## Import modules

For NixOS, add `inputs.example.nixosModules.default` to `modules` and set `services.hello-nix-template.enable = true;`. It registers a oneshot systemd unit that runs the same package output. The module's `package` option can override that package.

For Home Manager, add `inputs.example.homeManagerModules.default` to `modules` and set `programs.hello-nix-template.enable = true;`. The module has a `package` option for overrides.

## Tests and changes

`make fmt`, `make lint`, `make check`, `make build`, `make test`, and `make ci` require the committed lockfiles. They cover formatting, static analysis, output evaluation, package build/run and fast module evaluation. Linux checks evaluate the NixOS module disabled, enabled and with a package override. Home Manager uses `lib.evalModules` with a small mock declaration of `home.packages`; this verifies the module's option behavior, not integration against an installed Home Manager release. `make test-vm` runs the Linux-only NixOS VM integration test and may take longer; it is intentionally outside `make ci`.

The example systemd service is opt-in and runs as a dynamic unprivileged user with a read-only system view and no capabilities. Replace `package/default.nix` with your executable derivation and update the service behavior, options and tests. Keep the package definition as the shared source of truth so package and module outputs do not drift. The module defaults to this flake's package build; set its `package` option when a consuming project needs a build from its own nixpkgs revision.
