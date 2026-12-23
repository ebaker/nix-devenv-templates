{ pkgs, ... }:
{
  packages = with pkgs; [
    gnumake
    nixfmt-tree
    statix
    deadnix
  ];
  git-hooks.hooks = {
    convco.enable = true;
    nixfmt.enable = true;
    statix.enable = true;
    deadnix.enable = true;
    end-of-file-fixer = {
      enable = true;
      excludes = [ "^(devenv|flake)\\.lock$" ];
    };
    trim-trailing-whitespace.enable = true;
    check-merge-conflicts.enable = true;
  };
}
