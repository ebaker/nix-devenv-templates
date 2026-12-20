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
    end-of-file-fixer.enable = true;
    trim-trailing-whitespace.enable = true;
    check-merge-conflicts.enable = true;
  };
}
