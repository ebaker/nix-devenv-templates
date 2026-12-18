{ pkgs, ... }:

{
  languages.javascript = {
    enable = true;
    package = pkgs.nodejs_22;
    pnpm.enable = true;
    pnpm.install.enable = true;
  };

  languages.typescript.enable = true;

  # Loads .env (DATABASE_URL, POSTGRES_PASSWORD) into the shell; `cp .env.example .env` to create it
  dotenv.enable = true;

  packages = [ pkgs.gnumake ];

  # Runs on commit once the shell has been entered in a git repo
  git-hooks.hooks = {
    # Biome from node_modules (the version pinned in package.json), not a second copy from Nix
    biome = {
      enable = true;
      package = pkgs.writeShellScriptBin "biome" ''exec pnpm exec biome "$@"'';
    };
    nixfmt.enable = true;
  };

  enterShell = ''
    node --version
  '';
}
