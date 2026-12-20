{
  description = "devenv project templates";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

  outputs =
    { nixpkgs, ... }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];
      forAll = f: nixpkgs.lib.genAttrs systems (s: f nixpkgs.legacyPackages.${s});
    in
    {
      # nix fmt: nixfmt via treefmt, which walks git-tracked files only (nix fmt -- --ci to verify)
      formatter = forAll (pkgs: pkgs.nixfmt-tree);

      templates = {
        default = {
          path = ./templates/default;
          welcomeText = ''
            Pick a template by name:

            - `nix flake init -t github:ebaker/nix-devenv-templates#base`
            - `nix flake init -t github:ebaker/nix-devenv-templates#python`
            - `nix flake init -t github:ebaker/nix-devenv-templates#typescript`
            - `nix flake init -t github:ebaker/nix-devenv-templates#typescript-vite`
            - `nix flake init -t github:ebaker/nix-devenv-templates#nextjs`
            - `nix flake init -t github:ebaker/nix-devenv-templates#rust`
            - `nix flake init -t github:ebaker/nix-devenv-templates#godot-dotnet`

            You can delete the empty `.gitkeep` that this wrote.
          '';
          description = "Lists the available templates; pick one by name (#python, #typescript, ...)";
        };
        base = {
          path = ./templates/base;
          welcomeText = ''
            A bare devenv project with git hooks and CI, and no language yet.

            - `direnv allow` (or `devenv shell`)
            - enable your language in `devenv.nix`, then add `build`, `test` and `lint` targets to the `Makefile`
            - commit `devenv.lock` once it appears, so versions stay pinned
          '';
          description = "Bare devenv project: git hooks, CI, editorconfig, no language";
        };
        nextjs = {
          path = ./templates/nextjs;
          welcomeText = ''
            Next.js + Postgres, bootstrapped with the current create-next-app. It runs with plain Docker once bootstrapped.

            - `git init`, then `direnv allow` (or `devenv shell`)
            - `make bootstrap` once: scaffolds with create-next-app and adds the Postgres, migration and Docker layers
            - `make dev` for development, or `make up` / `docker compose up --build` for the whole stack
            - commit everything, including `devenv.lock` and `pnpm-lock.yaml`
          '';
          description = "Next.js (App Router) + Postgres with Docker Compose, Biome, TypeScript";
        };
        python = {
          path = ./templates/python;
          welcomeText = ''
            Python 3.12 venv with pip, uv, ruff and pytest.

            - `direnv allow` (or `devenv shell`)
            - `make` lists the targets
            - commit `devenv.lock` once it appears, so versions stay pinned
          '';
          description = "Python 3 + venv + pip/uv + ruff";
        };
        godot-dotnet = {
          path = ./templates/godot-dotnet;
          welcomeText = ''
            Godot 4.7 Mono and .NET 10, with a hello-world project and Windows, Linux and macOS export presets.

            - `direnv allow` (or `devenv shell`)
            - `make` lists the targets: `import`, `build`, `lint`, `export`
            - commit `devenv.lock` once it appears, so versions stay pinned
          '';
          description = "Godot 4.7 (Mono) with .NET 10 SDK, export templates, headless import/export";
        };
        typescript = {
          path = ./templates/typescript;
          welcomeText = ''
            Node 22, pnpm and TypeScript.

            - `direnv allow` (or `devenv shell`)
            - `make` lists the targets
            - commit `devenv.lock` once it appears, so versions stay pinned
          '';
          description = "Node 22 + pnpm + TypeScript";
        };
        typescript-vite = {
          path = ./templates/typescript-vite;
          welcomeText = ''
            React + TypeScript + Vite, scaffolded with the current create-vite.

            - `git init`, then `direnv allow` (or `devenv shell`)
            - `make bootstrap` once: scaffolds the app and adds Biome and tests
            - `make dev` starts the Vite server on :5173
            - commit everything, including `devenv.lock` and `pnpm-lock.yaml`
          '';
          description = "React + TypeScript + Vite with Biome and node tests";
        };
        rust = {
          path = ./templates/rust;
          welcomeText = ''
            Rust toolchain from nixpkgs.

            - `make test` runs the hello-world test
            - `direnv allow` (or `devenv shell`)
            - `make` lists the targets
            - commit `devenv.lock` once it appears, so versions stay pinned
          '';
          description = "Rust stable toolchain via devenv";
        };
      };
    };
}
