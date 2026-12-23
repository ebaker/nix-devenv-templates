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
  # Godot 4.8 and 2dog's xUnit host target .NET 10.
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
    pkgs.bubblewrap
    pkgs.fontconfig
    pkgs.xvfb-run
    pkgs.mesa
    pkgs.libglvnd
  ];

  # Workaround: nixpkgs-unstable's prek (0.6.1+) registers hooks in Git config when the git on PATH
  # (devenv's) is 2.54+, writing no .git/hooks files, so commits made with an older system git (such
  # as Apple's) run no hooks, and devenv warns that the install is incomplete. Python pre-commit writes
  # .git/hooks files that every git runs. Cause: https://github.com/j178/prek/pull/3126
  # Remove this line once devenv/prek install hook files for older gits.
  git-hooks.package = pkgs.pre-commit;

  # Runs on commit once the shell has been entered in a git repo
  git-hooks.hooks = {
    convco.enable = true;
    nixfmt.enable = true;
    dotnet-format = {
      enable = true;
      name = "dotnet format";
      entry = "make lint";
      files = "\\.cs$";
      pass_filenames = false;
    };
  };

  env = {
    DOTNET_CLI_TELEMETRY_OPTOUT = "1";
    DOTNET_NOLOGO = "1";
  }
  // lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
    # 2dog loads fontconfig dynamically in its embedded Godot engine.
    LD_LIBRARY_PATH = lib.makeLibraryPath [ pkgs.fontconfig.lib ];
  };

  enterShell = ''
    # devenv leaves TMPDIR empty on macOS, which breaks NuGet ("NuGet-Migrations ... ENOENT")
    export TMPDIR="''${TMPDIR:-/tmp}"
  ''
  + lib.optionalString hasGodot ''
    # nixpkgs names the unwrapped Mono editor godot.<arch>.editor.<version>.mono.
    # Keep the glob to handle architecture/version changes, but fail clearly if nixpkgs changes the convention.
    GODOT_BIN=""
    for candidate in ${godot.unwrapped}/libexec/godot.*.editor.*.mono; do
      if [ -x "$candidate" ]; then
        GODOT_BIN="$candidate"
        break
      fi
    done
    if [ -z "$GODOT_BIN" ]; then
      echo "Could not find executable Godot Mono editor under ${godot.unwrapped}/libexec (expected godot.*.editor.*.mono)" >&2
      return 1
    fi
    export GODOT_BIN

    # Export templates (Windows, Linux, macOS, Mono) come from nixpkgs; link them where Godot looks.
    tpl="${godot.export-templates-bin}/share/godot/export_templates"
    ver="$(ls "$tpl")"
    mkdir -p "${dataHome}/export_templates"
    # Preserve templates installed by the user from the editor; never remove their files.
    if [ -d "${dataHome}/export_templates/$ver" ] && [ ! -L "${dataHome}/export_templates/$ver" ]; then
      echo "Keeping existing export templates at ${dataHome}/export_templates/$ver" >&2
    else
      ln -sfn "$tpl/$ver" "${dataHome}/export_templates/$ver"
    fi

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
