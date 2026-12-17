# Add to your devenv.nix:  imports = [ ./devenv.agents.nix ];
{ pkgs, ... }:

{
  dotenv.enable = true;

  packages = [
    pkgs.opencode
    pkgs.codex
    # pkgs.claude-code  # unfree: needs `nixpkgs: allowUnfree: true` in devenv.yaml
  ];
}
