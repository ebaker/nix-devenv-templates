{ pkgs, ... }:

{
  packages = [
    pkgs.gnumake
    pkgs.pre-commit
  ];

  # Add your language here, for example:
  #   languages.python.enable = true;
  # See https://devenv.sh/languages/ for the list.

  # Runs on commit once the shell has been entered in a git repo
  git-hooks.hooks = {
    convco.enable = true;
    nixfmt.enable = true;
    end-of-file-fixer = {
      enable = true;
      excludes = [ "^(devenv|flake)\\.lock$" ];
    };
    trim-trailing-whitespace.enable = true;
    check-merge-conflicts.enable = true;
  };
}
