{ pkgs, ... }:

{
  languages.javascript = {
    enable = true;
    package = pkgs.nodejs_26;
    pnpm.enable = true;
    pnpm.install.enable = true;
  };

  # Loads .env (DATABASE_URL, POSTGRES_PASSWORD) into the shell; `make setup` creates it (random password)
  dotenv.enable = true;

  packages = [ pkgs.gnumake ];

  # Runs on commit once the shell has been entered in a git repo
  git-hooks.hooks = {
    convco.enable = true;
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
