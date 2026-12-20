{
  description = "Reusable Nix package and module example";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

  outputs =
    { self, nixpkgs }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];
      forAllSystems = nixpkgs.lib.genAttrs systems;
      packageFor = system: import ./package { pkgs = nixpkgs.legacyPackages.${system}; };

      nixosChecks =
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          module = self.nixosModules.default;
          disabled = nixpkgs.lib.nixosSystem {
            inherit system;
            modules = [ module ];
          };
          enabled = nixpkgs.lib.nixosSystem {
            inherit system;
            modules = [
              module
              { services.hello-nix-template.enable = true; }
            ];
          };
          overriddenPackage = pkgs.writeShellApplication {
            name = "hello-nix-template";
            text = "echo overridden";
          };
          overridden = nixpkgs.lib.nixosSystem {
            inherit system;
            modules = [
              module
              {
                services.hello-nix-template = {
                  enable = true;
                  package = overriddenPackage;
                };
              }
            ];
          };
        in
        {
          nixos-module-evaluate = pkgs.runCommand "nixos-module-evaluate" { } ''
            test '${builtins.toJSON (builtins.hasAttr "hello-nix-template" disabled.config.systemd.services)}' = false
            test '${enabled.config.systemd.services.hello-nix-template.serviceConfig.ExecStart}' = '${self.packages.${system}.hello}/bin/hello-nix-template'
            test '${builtins.toJSON enabled.config.systemd.services.hello-nix-template.serviceConfig.DynamicUser}' = true
            test '${overridden.config.systemd.services.hello-nix-template.serviceConfig.ExecStart}' = '${overriddenPackage}/bin/hello-nix-template'
            touch $out
          '';
        }
        // nixpkgs.lib.optionalAttrs (system == "x86_64-linux") {
          vm-integration = pkgs.testers.runNixOSTest (import ./tests/vm.nix { inherit self; });
        };

      homeManagerChecks =
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          inherit (nixpkgs) lib;
          options = {
            options.home.packages = lib.mkOption {
              type = lib.types.listOf lib.types.package;
              default = [ ];
            };
          };
          module = self.homeManagerModules.default;
          disabled = lib.evalModules {
            modules = [
              options
              module
            ];
            specialArgs = { inherit pkgs; };
          };
          enabled = lib.evalModules {
            modules = [
              options
              module
              { programs.hello-nix-template.enable = true; }
            ];
            specialArgs = { inherit pkgs; };
          };
          overriddenPackage = pkgs.writeShellApplication {
            name = "hello-nix-template";
            text = "echo overridden";
          };
          overridden = lib.evalModules {
            modules = [
              options
              module
              {
                programs.hello-nix-template = {
                  enable = true;
                  package = overriddenPackage;
                };
              }
            ];
            specialArgs = { inherit pkgs; };
          };
        in
        {
          home-manager-module-mock-evaluate = pkgs.runCommand "home-manager-module-mock-evaluate" { } ''
            test '${toString (builtins.length disabled.config.home.packages)}' = 0
            test '${
              builtins.toJSON (builtins.elem self.packages.${system}.hello enabled.config.home.packages)
            }' = true
            test '${builtins.toJSON (builtins.elem overriddenPackage overridden.config.home.packages)}' = true
            touch $out
          '';
        };
    in
    {
      packages = forAllSystems (system: {
        hello = packageFor system;
        default = self.packages.${system}.hello;
      });
      formatter = forAllSystems (system: nixpkgs.legacyPackages.${system}.nixfmt-tree);
      nixosModules.default = import ./modules/nixos { inherit self; };
      homeManagerModules.default = import ./modules/home-manager { inherit self; };
      checks = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          portableChecks = {
            package-runs = pkgs.runCommand "hello-package-runs" { } ''
              ${self.packages.${system}.hello}/bin/hello-nix-template > output
              grep -Fx 'Hello from a reusable Nix package!' output
              touch $out
            '';
          }
          // homeManagerChecks system;
        in
        portableChecks // nixpkgs.lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux (nixosChecks system)
      );
    };
}
