{ lib, pkgs, ... }:

let
  pyproject = builtins.fromTOML (builtins.readFile ./.python-playwright/pyproject.toml);
  playwrightDependency = builtins.head (
    builtins.filter (dependency: lib.hasPrefix "playwright==" dependency) pyproject.project.dependencies
  );
  playwrightVersion = lib.removePrefix "playwright==" playwrightDependency;
  browserVersion = pkgs.playwright-driver.version;
  clientBrowserVersion = lib.versions.majorMinor playwrightVersion;
  driverBrowserVersion = lib.versions.majorMinor browserVersion;
in
{
  assertions = [
    {
      assertion = clientBrowserVersion == driverBrowserVersion;
      message = "Python Playwright ${playwrightVersion} and Nix browser driver ${browserVersion} must have the same major/minor version.";
    }
  ];

  packages = [
    pkgs.uv
  ]
  ++ lib.optionals pkgs.stdenv.isLinux [ pkgs.playwright-driver.browsers-chromium ];

  # uv scoped to the add-on's own project and venv (.python-playwright/.venv). A Python host's devenv
  # points UV_PROJECT_ENVIRONMENT and VIRTUAL_ENV at the host venv, and `uv sync` there would replace its packages.
  scripts.python-playwright = {
    description = "uv for .python-playwright, isolated from the host project's Python environment";
    exec = ''
      unset UV_PROJECT_ENVIRONMENT VIRTUAL_ENV
      exec uv --project "$DEVENV_ROOT/.python-playwright" "$@"
    '';
  };

  # The Python client and browser driver must stay on the same major/minor.
  # On macOS, install Chromium into Playwright's normal user cache instead.
  env = lib.mkIf pkgs.stdenv.isLinux {
    PLAYWRIGHT_BROWSERS_PATH = "${pkgs.playwright-driver.browsers-chromium}";
    # uv installs greenlet wheels outside Nix, so expose their C++ runtime.
    LD_LIBRARY_PATH = lib.makeLibraryPath [ pkgs.stdenv.cc.cc.lib ];
  };
}
