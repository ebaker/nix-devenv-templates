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
            - `nix flake init -t github:ebaker/nix-devenv-templates#python`
            - `nix flake init -t github:ebaker/nix-devenv-templates#typescript`
            - `nix flake init -t github:ebaker/nix-devenv-templates#typescript-vite`
            - `nix flake init -t github:ebaker/nix-devenv-templates#typescript-nextjs`
            - `nix flake init -t github:ebaker/nix-devenv-templates#rust`
            - `nix flake init -t github:ebaker/nix-devenv-templates#godot-dotnet`

            Add-ons, from an existing project's root:

            - `nix flake init -t github:ebaker/nix-devenv-templates#secrets-sops-addon`
            - `nix flake init -t github:ebaker/nix-devenv-templates#typescript-playwright-addon`
            - `nix flake init -t github:ebaker/nix-devenv-templates#python-playwright-addon`
            - `nix flake init -t github:ebaker/nix-devenv-templates#shell-addon`
            - `nix flake init -t github:ebaker/nix-devenv-templates#docker-compose-addon`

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
        secrets-sops-addon = {
          path = ./templates/secrets-sops-addon;
          welcomeText = ''
            Add SOPS and age secret handling to an application project.

            - Read `SECRETS-SOPS.md` and replace the placeholder age recipients in `.sops.yaml`
            - Import `devenv.secrets-sops.nix` and merge `secrets-sops.gitignore` into the existing project
            - Create and encrypt `secrets.yaml`, then run commands with `sops exec-env`
          '';
          description = "SOPS + age secrets add-on: encrypted application secrets injected per command";
        };
        typescript-playwright-addon = {
          path = ./templates/typescript-playwright-addon;
          welcomeText = ''
            Add a pinned Playwright Test project and direct browser automation example to an existing devenv project.

            - Read `TYPESCRIPT-PLAYWRIGHT.md` and import `devenv.typescript-playwright.nix`
            - Run `npm --prefix .typescript-playwright install`
            - Run tests with `npm --prefix .typescript-playwright test`
          '';
          description = "TypeScript Playwright Test and browser automation add-on";
        };
        python-playwright-addon = {
          path = ./templates/python-playwright-addon;
          welcomeText = ''
            Add pinned Python Playwright tests and browser automation to an existing project.

            - Read `PYTHON-PLAYWRIGHT.md` and import `devenv.python-playwright.nix`
            - Run `python-playwright sync --locked`
            - Run `python-playwright run --locked pytest .python-playwright/tests`
          '';
          description = "Python Playwright tests and browser automation add-on";
        };
        shell-addon = {
          path = ./templates/shell-addon;
          welcomeText = ''
            Add ShellCheck and shfmt to an existing devenv project.

            - Read `SHELL.md` and import `devenv.shell.nix`
            - Add the script checks to the host project's existing `make ci`
            - Add Bats separately only when behavior tests are useful
          '';
          description = "ShellCheck and shfmt add-on for shell scripts in existing projects";
        };
        docker-compose-addon = {
          path = ./templates/docker-compose-addon;
          welcomeText = ''
            Add Docker Compose files for development and production to an existing project.

            - Read `DOCKER-COMPOSE.md`; Docker with the Compose plugin comes from the system
            - `docker compose up -d --wait` runs the development stack (`compose.yaml` + `compose.override.yaml`)
            - `docker compose -f compose.yaml -f compose.production.yaml up -d --wait` runs production
          '';
          description = "Docker Compose add-on with development and production configuration";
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
            Python with a uv-managed venv, ruff, ty and pytest.

            - `direnv allow` (or `devenv shell`): uv installs the packages from `uv.lock`
            - `uv add <pkg>` adds a dependency; commit `pyproject.toml` and `uv.lock` together
            - `make` lists the targets
            - commit `devenv.lock` once it appears, so versions stay pinned
          '';
          description = "Python + uv (pyproject.toml, uv.lock) + ruff + ty + pytest";
        };
        godot-dotnet = {
          path = ./templates/godot-dotnet;
          welcomeText = ''
            Godot (.NET build) with C#, 2dog xUnit tests, and Windows, Linux and macOS export presets.

            - `direnv allow` (or `devenv shell`)
            - `make` lists the targets: `godot-import`, `build`, `test`, `lint`, `godot-export`
            - `make ci` checks formatting, builds, imports assets and runs tests
            - commit `devenv.lock` once it appears, so versions stay pinned
          '';
          description = "Godot (.NET build) with C#, 2dog xUnit, export presets, headless import/export";
        };
        typescript = {
          path = ./templates/typescript;
          welcomeText = ''
            Node, pnpm and TypeScript.

            - `direnv allow` (or `devenv shell`)
            - `make` lists the targets
            - commit `devenv.lock` once it appears, so versions stay pinned
          '';
          description = "Node + pnpm + TypeScript";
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

            - `direnv allow` (or `devenv shell`)
            - `make` lists the targets; `make ci` runs the format check, Clippy, tests and build
            - commit `devenv.lock` once it appears, so versions stay pinned
          '';
          description = "Rust stable toolchain via devenv";
        };
      };
    };
}
