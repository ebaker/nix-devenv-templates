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
            - `nix flake init -t github:ebaker/nix-devenv-templates#nix`
            - `nix flake init -t github:ebaker/nix-devenv-templates#compose`
            - `nix flake init -t github:ebaker/nix-devenv-templates#secrets`
            - `nix flake init -t github:ebaker/nix-devenv-templates#typescript-addon-playwright`
            - `nix flake init -t github:ebaker/nix-devenv-templates#python-addon-playwright`
            - `nix flake init -t github:ebaker/nix-devenv-templates#shell-addon`
            - `nix flake init -t github:ebaker/nix-devenv-templates#python`
            - `nix flake init -t github:ebaker/nix-devenv-templates#typescript`
            - `nix flake init -t github:ebaker/nix-devenv-templates#typescript-vite`
            - `nix flake init -t github:ebaker/nix-devenv-templates#typescript-nextjs`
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
            - enable your language in `devenv.nix`, then add `build`, `test` and `lint` targets to the `Makefile` and to `ci`; they call the tools directly, so they also work without devenv (see README)
            - commit `devenv.lock` once it appears, so versions stay pinned
          '';
          description = "Bare devenv project: git hooks, CI, editorconfig, no language";
        };
        nix = {
          path = ./templates/nix;
          welcomeText = ''
            Nix package and module starter for NixOS, Home Manager and reusable flake outputs.

            - `git init`, then `make init` to create the project's `flake.lock` and `devenv.lock`
            - commit both lockfiles so builds use the same pinned inputs
            - `direnv allow` (or `devenv shell`)
            - `make` lists targets; `make ci` runs fast checks
            - `make test-vm` runs the optional Linux VM integration test
          '';
          description = "Nix package, NixOS service and Home Manager module";
        };
        compose = {
          path = ./templates/compose;
          welcomeText = ''
            Self-hosted service deployment managed with standard Docker Compose.

            - Copy `.env.example` to `.env`, then `make up`
            - `make ci` validates configuration without a container daemon
            - `make test` runs an isolated runtime smoke test when Docker is available
          '';
          description = "Self-hosted service deployment with Docker Compose";
        };
        secrets = {
          path = ./templates/secrets;
          welcomeText = ''
            Add SOPS and age secret handling to an application project.

            - Read `SECRETS.md` and replace the placeholder age recipients in `.sops.yaml`
            - Import `devenv.secrets.nix` and merge `secrets.gitignore` into the existing project
            - Create and encrypt `secrets.yaml`, then run commands with `sops exec-env`
          '';
          description = "SOPS + age encrypted application secrets injected per command";
        };
        typescript-addon-playwright = {
          path = ./templates/typescript-addon-playwright;
          welcomeText = ''
            Add a pinned Playwright Test project and direct browser automation example to an existing devenv project.

            - Read `PLAYWRIGHT-TYPESCRIPT.md` and import `devenv.playwright.nix`
            - Run `npm --prefix .playwright install`
            - Run tests with `npm --prefix .playwright test`
          '';
          description = "Playwright Test and browser automation add-on for existing projects";
        };
        python-addon-playwright = {
          path = ./templates/python-addon-playwright;
          welcomeText = ''
            Add pinned Python Playwright tests and browser automation to an existing project.

            - Read `PLAYWRIGHT-PYTHON.md` and import `devenv.playwright-python.nix`
            - Run `playwright-python sync --locked`
            - Run `playwright-python run --locked pytest .playwright-python/tests`
          '';
          description = "Python Playwright tests and browser automation add-on";
        };
        shell-addon = {
          path = ./templates/shell-addon;
          welcomeText = ''
            Add ShellCheck and shfmt to an existing devenv project.

            - Read `SHELL-SCRIPTS.md` and import `devenv.shell-scripts.nix`
            - Add the script checks to the host project's existing `make ci`
            - Add Bats separately only when behavior tests are useful
          '';
          description = "ShellCheck and shfmt add-on for shell scripts in existing projects";
        };
        typescript-nextjs = {
          path = ./templates/typescript-nextjs;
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
            Python 3.15 with a uv-managed venv, ruff, ty and pytest.

            - `direnv allow` (or `devenv shell`): uv installs the packages from `uv.lock`
            - `uv add <pkg>` adds a dependency; commit `pyproject.toml` and `uv.lock` together
            - `make` lists the targets
            - commit `devenv.lock` once it appears, so versions stay pinned
          '';
          description = "Python 3.15 + uv (pyproject.toml, uv.lock) + ruff + ty + pytest";
        };
        godot-dotnet = {
          path = ./templates/godot-dotnet;
          welcomeText = ''
            Godot 4.8 Mono and .NET 10, 2dog xUnit tests, and Windows, Linux and macOS export presets.

            - `direnv allow` (or `devenv shell`)
            - `make` lists the targets: `godot-import`, `build`, `test`, `lint`, `godot-export`
            - `make ci` checks formatting, builds, imports assets and runs tests
            - commit `devenv.lock` once it appears, so versions stay pinned
          '';
          description = "Godot 4.8 (Mono) with .NET 10 SDK, 2dog xUnit, export templates, headless import/export";
        };
        typescript = {
          path = ./templates/typescript;
          welcomeText = ''
            Node 26 LTS, pnpm and TypeScript.

            - `direnv allow` (or `devenv shell`)
            - `make` lists the targets
            - commit `devenv.lock` once it appears, so versions stay pinned
          '';
          description = "Node 26 LTS + pnpm + TypeScript";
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
          description = "React + TypeScript + Vite with Biome and Vitest";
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
