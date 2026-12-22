#!/usr/bin/env bash
# Simulates a user without Nix: runs a template's `make ci` with the tools on PATH and no devenv.
# The tools come from `nix shell` here, standing in for a system install (rustup, nvm, pipx, ...).
# Usage: tests/plain.sh <compose|python|typescript|typescript-nextjs|rust>
set -euo pipefail
t="${1:?usage: tests/plain.sh <template>}"
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

if command -v devenv >/dev/null 2>&1; then
  echo "devenv is on PATH; this test needs it absent. Run it from a shell without devenv." >&2
  exit 2
fi

case "$t" in
  compose) pkgs=(docker docker-compose curl python3) ;;
  python) pkgs=(python315 ruff ty python315Packages.pytest) ;;
  typescript | typescript-nextjs) pkgs=(nodejs_26 pnpm git) ;;
  rust) pkgs=(cargo rustc clippy rustfmt) ;;
  *) echo "no plain test for: $t" >&2; exit 2 ;;
esac
args=()
for p in "${pkgs[@]}"; do args+=("nixpkgs#$p"); done

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
cd "$tmp"
git init -q .
nix flake init -t "$root#$t" >/dev/null

# Nix's rustc targets a newer macOS than the system linker assumes; a rustup install does not warn
export MACOSX_DEPLOYMENT_TARGET="${MACOSX_DEPLOYMENT_TARGET:-14.0}"

steps='make ci'
[[ "$t" == typescript-nextjs ]] && steps='make bootstrap && make ci'

echo "== $t without Nix: $steps"
nix shell "${args[@]}" -c bash -c "$steps"
echo "PLAIN PASS $t"
