{ self }:
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.services.hello-nix-template;
in
{
  options.services.hello-nix-template = {
    enable = lib.mkEnableOption "the example hello Nix service";
    package = lib.mkOption {
      type = lib.types.package;
      default = self.packages.${pkgs.stdenv.hostPlatform.system}.hello;
      description = "Package providing the hello-nix-template executable.";
    };
  };

  config = lib.mkIf cfg.enable {
    systemd.services.hello-nix-template = {
      description = "Example Nix template service";
      wantedBy = [ "multi-user.target" ];
      serviceConfig = {
        Type = "oneshot";
        ExecStart = "${cfg.package}/bin/hello-nix-template";
        DynamicUser = true;
        NoNewPrivileges = true;
        PrivateTmp = true;
        ProtectHome = true;
        ProtectSystem = "strict";
        CapabilityBoundingSet = "";
        AmbientCapabilities = "";
      };
    };
  };
}
