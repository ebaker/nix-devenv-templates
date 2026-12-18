{ pkgs, ... }:

{
  languages.rust.enable = true;

  packages = [ pkgs.gnumake ];

  # Runs on commit once the shell has been entered in a git repo
  git-hooks.hooks = {
    rustfmt.enable = true;
    clippy.enable = true;
    nixfmt.enable = true;
  };
}
