{ pkgs, ... }:

{
  languages.javascript = {
    enable = true;
    package = pkgs.nodejs_22;
    pnpm.enable = true;
    pnpm.install.enable = true;
  };

  languages.typescript.enable = true;

  packages = [
    pkgs.gnumake
    pkgs.biome
  ];

  # Runs on commit once the shell has been entered in a git repo
  git-hooks.hooks = {
    biome.enable = true;
    nixfmt.enable = true;
  };

  enterShell = ''
    node --version
    tsc --version
  '';
}
