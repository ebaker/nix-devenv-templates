#!/usr/bin/env bash
# Simulates a user without devenv: runs a template's `make ci` with tools on PATH.
# The tools come from `nix shell` here, standing in for a system install (rustup, nvm, pipx, ...).
# Usage: tests/plain.sh <base|compose|python|typescript|typescript-vite|typescript-nextjs|rust|godot-dotnet>
set -euo pipefail
t="${1:?usage: tests/plain.sh <template>}"
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

case "$t" in
  # base has no checks of its own: this proves the Makefile runs without devenv (no pre-commit needed)
  base) args=(nixpkgs#gnumake nixpkgs#bash nixpkgs#coreutils nixpkgs#git) ;;
  compose) args=(nixpkgs#gnumake nixpkgs#bash nixpkgs#coreutils nixpkgs#docker nixpkgs#docker-compose nixpkgs#curl nixpkgs#python3) ;;
  python) args=(nixpkgs#gnumake nixpkgs#bash nixpkgs#coreutils nixpkgs#python315 nixpkgs#uv nixpkgs#ruff nixpkgs#ty) ;;
  typescript | typescript-vite | typescript-nextjs)
    # Match the templates' devenv.yaml input: system nixpkgs may lag this Node release.
    args=(
      nixpkgs#gnumake
      nixpkgs#bash
      nixpkgs#coreutils
      nixpkgs#git
      github:cachix/devenv-nixpkgs/rolling#nodejs_26
      github:cachix/devenv-nixpkgs/rolling#pnpm
    )
    ;;
  rust) args=(nixpkgs#gnumake nixpkgs#bash nixpkgs#coreutils nixpkgs#cargo nixpkgs#rustc nixpkgs#clippy nixpkgs#rustfmt nixpkgs#stdenv.cc) ;;
  godot-dotnet)
    # Linux only. Match the template's devenv.yaml input: devenv-nixpkgs/rolling lacks godot_4_8-mono.
    unstable=github:NixOS/nixpkgs/nixpkgs-unstable
    args=(nixpkgs#gnumake nixpkgs#bash nixpkgs#coreutils nixpkgs#git "$unstable#dotnet-sdk_10" "$unstable#godot_4_8-mono" "$unstable#xdg-user-dirs")
    # What a distro install provides: Godot under a name other than `godot` (README: set GODOT_BIN),
    # and fontconfig and ICU in the system library path, which 2dog's embedded engine and .NET load.
    export GODOT_BIN=godot-mono DOTNET_CLI_TELEMETRY_OPTOUT=1 DOTNET_NOLOGO=1
    for lib in fontconfig.lib icu; do
      LD_LIBRARY_PATH="$(nix build --no-link --print-out-paths "$unstable#$lib" | head -n1)/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
    done
    export LD_LIBRARY_PATH
    # Godot's embedded .NET host finds the runtime through DOTNET_ROOT or a standard install location
    # (/usr/share/dotnet, /usr/lib/dotnet); the Nix SDK is in neither, as with Microsoft's dotnet-install script.
    DOTNET_ROOT="$(nix build --no-link --print-out-paths "$unstable#dotnet-sdk_10.unwrapped")/share/dotnet"
    export DOTNET_ROOT
    ;;
  *) echo "no plain test for: $t" >&2; exit 2 ;;
esac

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
mkdir "$tmp/project"
# Environment for the checks only (nix itself keeps the real HOME)
check_env=()
if [[ "$t" == godot-dotnet ]]; then
  # Keep Godot's editor settings and the NuGet cache out of the real home, as tests/run.sh does
  mkdir -p "$tmp/home/.config" "$tmp/home/.local/share"
  check_env=("HOME=$tmp/home" "XDG_CONFIG_HOME=$tmp/home/.config" "XDG_DATA_HOME=$tmp/home/.local/share")
fi
cd "$tmp/project"
git init -q .
nix flake init -t "$root#$t" >/dev/null

# Nix's rustc targets a newer macOS than the system linker assumes; a rustup install does not warn
export MACOSX_DEPLOYMENT_TARGET="${MACOSX_DEPLOYMENT_TARGET:-14.0}"

steps='make ci'
[[ "$t" == typescript-nextjs || "$t" == typescript-vite ]] && steps='make bootstrap && make ci'
# Use the Nix Python, never a uv-downloaded one; pytest comes from uv.lock
[[ "$t" == python ]] && steps='UV_PYTHON_DOWNLOADS=never uv sync --locked && . .venv/bin/activate && make ci'

echo "== $t without devenv: $steps"
nix shell "${args[@]}" -c env ${check_env[@]+"${check_env[@]}"} bash -c '
  # Remove host devenv from PATH so template Makefiles cannot wrap commands in devenv.
  filtered_path=()
  IFS=: read -r -a path_entries <<<"$PATH"
  for path_entry in "${path_entries[@]}"; do
    [[ -x "$path_entry/devenv" ]] || filtered_path+=("$path_entry")
  done
  PATH="$(IFS=:; echo "${filtered_path[*]}")"
  export PATH
  exec bash -c "$1"
' plain "$steps"
echo "PLAIN PASS $t"
