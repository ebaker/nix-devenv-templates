#!/usr/bin/env bash
# Runs a template's real workflow in a temp copy, inside its dev shell: format, lint, build, test (and, for Godot, three exports).
# Also fails if formatting changed any file, so templates must ship already formatted.
# Usage: tests/run.sh <base|python|typescript|typescript-vite|nextjs|rust|godot-dotnet>     (DEVENV overrides the devenv command)
set -euo pipefail
t="${1:?usage: tests/run.sh <template>}"
read -ra devenv <<<"${DEVENV:-devenv}"
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

# Initialise like a user does: nix flake init drops executable bits, so scripts must not rely on them.
# (It only sees git-tracked files: git add new files first.)
cd "$tmp"
git init -q .
nix flake init -t "$root#$t" >/dev/null
git add -A
git -c user.name=test -c user.email=test@example.com commit -q --no-verify -m baseline

if [[ "$t" == nextjs || "$t" == typescript-vite ]]; then
  echo "== make bootstrap (scaffolds with the current framework CLI; needs network)"
  "${devenv[@]}" shell -- make bootstrap
  git add -A
  git -c user.name=test -c user.email=test@example.com commit -q --no-verify -m bootstrapped
fi

case "$t" in
  base) steps="fmt ci" ;;
  python) steps="fmt ci" ;;
  typescript) steps="install fmt ci" ;;
  typescript-vite) steps="install fmt ci" ;;
  nextjs) steps="install fmt ci" ;;
  rust) steps="fmt ci" ;;
  godot-dotnet) steps="fmt ci" ;;
  *) echo "unknown template: $t" >&2; exit 2 ;;
esac

echo "== $t: make $steps"
"${devenv[@]}" shell -- make $steps

if [[ "$t" == nextjs ]]; then
  if [[ -z "${SKIP_DOCKER:-}" ]] && docker info >/dev/null 2>&1; then
    echo "== make test-db (needs Docker; SKIP_DOCKER=1 skips)"
    "${devenv[@]}" shell -- make test-db
    docker compose down -v
  else
    echo "== skipping make test-db: no Docker, or SKIP_DOCKER is set"
  fi
fi

if [[ "$t" == godot-dotnet ]]; then
  for pair in "Windows Desktop:build/Game.exe" "Linux:build/Game.x86_64" "macOS:build/Game.zip"; do
    preset="${pair%%:*}"
    out="${pair#*:}"
    echo "== export $preset"
    "${devenv[@]}" shell -- make export PRESET="$preset" OUT="$out"
    [[ -f "$tmp/$out" ]] || { echo "missing $out" >&2; exit 1; }
  done
fi

echo "== make clean"
"${devenv[@]}" shell -- make clean

if ! git diff --exit-code --stat; then
  echo "FAIL: formatting changed files; commit the formatted versions" >&2
  exit 1
fi
echo "PASS $t"
