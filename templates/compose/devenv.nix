{ pkgs, ... }:
{
  packages = with pkgs; [
    gnumake
    docker
    docker-compose
    curl
    python3
  ];
  git-hooks.hooks = {
    end-of-file-fixer = {
      enable = true;
      excludes = [ "^(devenv|flake)\\.lock$" ];
    };
    trim-trailing-whitespace.enable = true;
    check-merge-conflicts.enable = true;
  };
}
