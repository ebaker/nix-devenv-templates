{ pkgs, ... }:

{
  languages.python = {
    enable = true;
    package = pkgs.python315;
    venv.enable = true;
    venv.requirements = ./requirements.txt;
    uv.enable = true;
  };

  packages = [
    pkgs.gnumake
    pkgs.ruff
    pkgs.ty
  ];

  # Runs on commit once the shell has been entered in a git repo
  git-hooks.hooks = {
    ruff.enable = true;
    ruff-format.enable = true;
    nixfmt.enable = true;
  };

  enterShell = ''
    python --version
  '';
}
