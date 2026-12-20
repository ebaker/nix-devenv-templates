{ self }:
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.programs.hello-nix-template;
in
{
  options.programs.hello-nix-template = {
    enable = lib.mkEnableOption "the example hello Nix package";
    package = lib.mkOption {
      type = lib.types.package;
      default = self.packages.${pkgs.stdenv.hostPlatform.system}.hello;
      description = "Package providing the hello-nix-template executable.";
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = [ cfg.package ];
  };
}
