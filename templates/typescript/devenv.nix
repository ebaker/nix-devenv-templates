{ pkgs, ... }:

{
  languages.javascript = {
    enable = true;
    package = pkgs.nodejs_22;
    pnpm.enable = true;
    pnpm.install.enable = true;
  };

  languages.typescript.enable = true;

  scripts.typecheck.exec = "tsc --noEmit";

  enterShell = ''
    node --version
    tsc --version
  '';
}
