{ lib, pkgs, ... }:

let
  package = builtins.fromJSON (builtins.readFile ./.typescript-playwright/package.json);
  playwrightVersion = package.devDependencies.playwright;
in
lib.mkMerge [
  {
    # Use Nix's browser bundle on Linux, where Playwright's downloaded browser
    # cannot rely on ordinary system library paths. On macOS, use its own install.
    packages =
      assert
        playwrightVersion == pkgs.playwright-driver.version
        || throw "Playwright versions must match: npm package is ${playwrightVersion}, Nix driver is ${pkgs.playwright-driver.version}.";
      [ pkgs.nodejs_26 ]
      ++ lib.optionals pkgs.stdenv.isLinux [ pkgs.playwright-driver.browsers-chromium ];
  }
  (lib.mkIf pkgs.stdenv.isLinux {
    env.PLAYWRIGHT_BROWSERS_PATH = "${pkgs.playwright-driver.browsers-chromium}";
  })
]
