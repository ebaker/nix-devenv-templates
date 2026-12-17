{ pkgs, ... }:

{
  languages.python = {
    enable = true;
    package = pkgs.python312;
    venv.enable = true;
    venv.requirements = ./requirements.txt;
    uv.enable = true;
  };

  packages = [ pkgs.ruff ];

  scripts.test.exec = "pytest";

  enterShell = ''
    python --version
  '';
}
