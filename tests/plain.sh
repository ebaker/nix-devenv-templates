#!/usr/bin/env bash
# Simulates a user without devenv: runs a template's `make ci` with tools on PATH.
# The tools come from `nix shell` here, standing in for a system install (rustup, nvm, pipx, ...).
# Usage: tests/plain.sh <compose|python|typescript|typescript-vite|typescript-nextjs|rust>
set -euo pipefail
t="${1:?usage: tests/plain.sh <template>}"
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

case "$t" in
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
  *) echo "no plain test for: $t" >&2; exit 2 ;;
esac

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
cd "$tmp"
git init -q .
nix flake init -t "$root#$t" >/dev/null

# Nix's rustc targets a newer macOS than the system linker assumes; a rustup install does not warn
export MACOSX_DEPLOYMENT_TARGET="${MACOSX_DEPLOYMENT_TARGET:-14.0}"

steps='make ci'
[[ "$t" == typescript-nextjs || "$t" == typescript-vite ]] && steps='make bootstrap && make ci'
# Use the Nix Python, never a uv-downloaded one; pytest comes from uv.lock
[[ "$t" == python ]] && steps='UV_PYTHON_DOWNLOADS=never uv sync --locked && . .venv/bin/activate && make ci'

echo "== $t without devenv: $steps"
nix shell "${args[@]}" -c bash -c '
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
