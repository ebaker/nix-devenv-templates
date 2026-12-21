{ pkgs, lib, ... }:

let
  godot = pkgs.godot_4_8-mono;
  # Linux and Apple Silicon. On other platforms (Intel mac) only the .NET SDK is provided.
  hasGodot = lib.meta.availableOn pkgs.stdenv.hostPlatform godot;
  dataHome =
    if pkgs.stdenv.hostPlatform.isDarwin then
      "$HOME/Library/Application Support/Godot"
    else
      "\${XDG_DATA_HOME:-$HOME/.local/share}/godot";
in
{
  # Godot 4.8 projects target net10.0. nixpkgs' Godot wrapper puts a .NET 8 SDK first on PATH,
  # so run the unwrapped editor (see GODOT_BIN below) with the SDK from here.
  languages.dotnet = {
    enable = true;
    package = pkgs.dotnet-sdk_10;
  };

  packages = [
    pkgs.gnumake
    pkgs.coreutils
    pkgs.xdg-user-dirs
  ]
  ++ lib.optionals (hasGodot && pkgs.stdenv.hostPlatform.isLinux) [
    pkgs.xvfb-run
    pkgs.mesa
    pkgs.libglvnd
  ];

  # Runs on commit once the shell has been entered in a git repo
  git-hooks.hooks = {
    nixfmt.enable = true;
    dotnet-format = {
      enable = true;
      name = "dotnet format";
      entry = "dotnet format Game.sln --verify-no-changes";
      files = "\\.cs$";
      pass_filenames = false;
    };
  };

  env.DOTNET_CLI_TELEMETRY_OPTOUT = "1";
  env.DOTNET_NOLOGO = "1";

  enterShell = ''
    # devenv leaves TMPDIR empty on macOS, which breaks NuGet ("NuGet-Migrations ... ENOENT")
    export TMPDIR="''${TMPDIR:-/tmp}"
  ''
  + lib.optionalString hasGodot ''
    # Unwrapped editor binary (name differs per OS and arch)
    export GODOT_BIN="$(echo ${godot.unwrapped}/libexec/godot.*.editor.*.mono)"

    # Export templates (Windows, Linux, macOS, Mono) come from nixpkgs; link them where Godot looks.
    tpl="${godot.export-templates-bin}/share/godot/export_templates"
    ver="$(ls "$tpl")"
    mkdir -p "${dataHome}/export_templates"
    # A real folder (templates installed from the editor) would make ln create the link inside it
    if [ -d "${dataHome}/export_templates/$ver" ] && [ ! -L "${dataHome}/export_templates/$ver" ]; then
      rm -rf "${dataHome}/export_templates/$ver"
    fi
    ln -sfn "$tpl/$ver" "${dataHome}/export_templates/$ver"

    # WSL: the GPU pass-through can crash Godot (and the VM). Render in software with OpenGL instead.
    if [ -e /dev/dxg ]; then
      export LIBGL_ALWAYS_SOFTWARE=1 GALLIUM_DRIVER=llvmpipe VK_DRIVER_FILES=/dev/null VK_ICD_FILENAMES=/dev/null
    fi

    echo "Godot $("$GODOT_BIN" --version 2>/dev/null | head -n1), .NET $(dotnet --version)"
  '';

  # Convenience commands in the shell; the same scripts are used by `make` and work without Nix
  scripts =
    lib.optionalAttrs hasGodot {
      godot.exec = ''
        exec sh "$DEVENV_ROOT/scripts/godot.sh" "$@"
      '';
    }
    // lib.optionalAttrs (hasGodot && pkgs.stdenv.hostPlatform.isLinux) {
      # Runs Godot with a virtual display, for screenshots and tests that need real frames.
      godot-xvfb.exec = ''
        exec env -u DISPLAY -u WAYLAND_DISPLAY xvfb-run -a -s "-screen 0 1280x720x24" sh "$DEVENV_ROOT/scripts/godot.sh" "$@"
      '';
    };
}
