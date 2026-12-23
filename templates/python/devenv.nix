{ pkgs, ... }:

{
  languages.python = {
    enable = true;
    package = pkgs.python315;
    venv.enable = true;
    # uv installs pyproject.toml's dependencies (and the dev group) from uv.lock on shell entry,
    # using this Nix Python instead of downloading one
    uv.enable = true;
    uv.sync.enable = true;
  };

  packages = [
    pkgs.gnumake
    pkgs.ruff
    pkgs.ty
  ];

  # Runs on commit once the shell has been entered in a git repo
  git-hooks.hooks = {
    convco.enable = true;
    ruff.enable = true;
    ruff-format.enable = true;
    nixfmt.enable = true;
  };

  enterShell = ''
    python --version
  '';
}
