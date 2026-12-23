#!/usr/bin/env bash
# Checks that `nix flake init -t <repo>#<name>` writes the expected files.
# `nix flake init` only sees git-tracked files, so `git add` new files before running this locally.
# Usage: tests/flake-init.sh
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
fail=0

expect() { # dir file...
  local dir="$1"
  shift
  for f in "$@"; do
    [[ -e "$dir/$f" ]] || { echo "  missing $f" >&2; fail=1; }
  done
}

init() { # name -> prints the new temp dir
  local d
  d="$(mktemp -d)"
  (cd "$d" && nix flake init -t "$root#$1" >/dev/null 2>&1) || { echo "  init $1 failed" >&2; fail=1; }
  echo "$d"
}

common=(.envrc .gitignore .gitattributes .editorconfig devenv.nix devenv.yaml Makefile README.md AGENTS.md CLAUDE.md .github/workflows/ci.yml)
extra() { # name -> template-specific files (a case, not an associative array: macOS bash is 3.2)
  case "$1" in
    base) echo "" ;;
    nix) echo "flake.nix package/default.nix modules/nixos/default.nix modules/home-manager/default.nix tests/vm.nix" ;;
    python) echo ".python-version hello.py test_hello.py pyproject.toml uv.lock" ;;
    typescript) echo ".nvmrc package.json pnpm-lock.yaml tsconfig.json biome.json src/index.ts src/index.test.ts" ;;
    typescript-vite) echo ".nvmrc scripts/bootstrap.mjs biome.json" ;;
    typescript-nextjs) echo ".nvmrc scripts/bootstrap.mjs scripts/setup-env.mjs scripts/smoke.sh app/page.tsx app/add-note.tsx app/api/notes/route.ts lib/db.ts lib/notes.ts lib/notes.test.ts lib/notes-handlers.ts lib/notes-handlers.test.ts tests/db.test.ts migrations/1797638400000_create-notes.sql .env.example Dockerfile compose.yaml" ;;
    rust) echo "rust-toolchain.toml Cargo.toml Cargo.lock src/main.rs .cargo/config.toml" ;;
    godot-dotnet) echo "project.godot Game.csproj Game.slnx Main.cs Main.cs.uid Main.tscn icon.svg icon.svg.import Directory.Build.props Directory.Build.targets packages.lock.json global.json Game.xunit/.gdignore Game.xunit/.gitignore Game.xunit/Game.xunit.csproj Game.xunit/MainSceneTests.cs Game.xunit/packages.lock.json test_scenes/README.md tests/runtime_smoke.gd tests/runtime_smoke.gd.uid scripts/dotnet.sh scripts/wsl-mount-namespace.sh scripts/godot.sh scripts/godot-import.sh scripts/godot-export.sh scripts/godot-runtime-test.sh export_presets.cfg" ;;
  esac
}

for t in base nix python typescript typescript-vite typescript-nextjs rust godot-dotnet; do
  echo "== init $t"
  d="$(init "$t")"
  # shellcheck disable=SC2046
  expect "$d" "${common[@]}" $(extra "$t")
  [[ -s "$d/.github/workflows/ci.yml" ]] || { echo "  ci.yml is empty" >&2; fail=1; }
  rm -rf "$d"
done

echo "== apply secrets add-on to base"
d="$(init base)"
snapshot="$(mktemp -d)"
for f in .envrc .gitignore README.md devenv.nix devenv.yaml; do cp "$d/$f" "$snapshot/$f"; done
(cd "$d" && nix flake init -t "$root#secrets-sops-addon" >/dev/null 2>&1) || {
  echo "  secrets add-on init failed on base" >&2
  fail=1
}
expect "$d" .sops.yaml devenv.secrets-sops.nix secrets.example.yaml secrets-sops.gitignore SECRETS-SOPS.md
for f in .envrc .gitignore README.md devenv.nix devenv.yaml; do
  cmp -s "$snapshot/$f" "$d/$f" || { echo "  secrets add-on changed existing $f" >&2; fail=1; }
done
rm -rf "$snapshot" "$d"

echo "== apply Python Playwright add-on to base"
d="$(init base)"
snapshot="$(mktemp -d)"
for f in .envrc .gitignore README.md devenv.nix devenv.yaml; do cp "$d/$f" "$snapshot/$f"; done
(cd "$d" && nix flake init -t "$root#python-playwright-addon" >/dev/null 2>&1) || {
  echo "  Python Playwright add-on init failed on base" >&2
  fail=1
}
expect "$d" devenv.python-playwright.nix PYTHON-PLAYWRIGHT.md .python-playwright/pyproject.toml .python-playwright/uv.lock .python-playwright/automation.py .python-playwright/tests/test_example.py .python-playwright/.gitignore
for f in .envrc .gitignore README.md devenv.nix devenv.yaml; do
  cmp -s "$snapshot/$f" "$d/$f" || { echo "  Python Playwright add-on changed existing $f" >&2; fail=1; }
done
rm -rf "$snapshot" "$d"

echo "== apply Playwright add-on to base"
d="$(init base)"
snapshot="$(mktemp -d)"
for f in .envrc .gitignore README.md devenv.nix devenv.yaml; do cp "$d/$f" "$snapshot/$f"; done
(cd "$d" && nix flake init -t "$root#typescript-playwright-addon" >/dev/null 2>&1) || {
  echo "  Playwright add-on init failed on base" >&2
  fail=1
}
expect "$d" devenv.typescript-playwright.nix TYPESCRIPT-PLAYWRIGHT.md .typescript-playwright/.gitignore .typescript-playwright/package.json .typescript-playwright/playwright.config.ts .typescript-playwright/tsconfig.json .typescript-playwright/tests/example.spec.ts .typescript-playwright/automation.mjs
for f in .envrc .gitignore README.md devenv.nix devenv.yaml; do
  cmp -s "$snapshot/$f" "$d/$f" || { echo "  Playwright add-on changed existing $f" >&2; fail=1; }
done
rm -rf "$snapshot" "$d"

echo "== apply shell add-on to base"
d="$(init base)"
snapshot="$(mktemp -d)"
cp -R "$d/." "$snapshot/"
(cd "$d" && nix flake init -t "$root#shell-addon" >/dev/null 2>&1) || {
  echo "  shell add-on init failed on base" >&2
  fail=1
}
expect "$d" devenv.shell.nix SHELL.md
for f in .envrc .gitignore .gitattributes .editorconfig README.md AGENTS.md CLAUDE.md Makefile devenv.nix devenv.yaml .github/workflows/ci.yml; do
  cmp -s "$snapshot/$f" "$d/$f" || { echo "  shell add-on changed existing $f" >&2; fail=1; }
done
rm -rf "$snapshot" "$d"

echo "== apply Docker Compose add-on to base"
d="$(init base)"
snapshot="$(mktemp -d)"
cp -R "$d/." "$snapshot/"
(cd "$d" && nix flake init -t "$root#docker-compose-addon" >/dev/null 2>&1) || {
  echo "  Docker Compose add-on init failed on base" >&2
  fail=1
}
expect "$d" compose.yaml compose.override.yaml compose.production.yaml .env.example DOCKER-COMPOSE.md
for f in .envrc .gitignore .gitattributes .editorconfig README.md AGENTS.md CLAUDE.md Makefile devenv.nix devenv.yaml .github/workflows/ci.yml; do
  cmp -s "$snapshot/$f" "$d/$f" || { echo "  Docker Compose add-on changed existing $f" >&2; fail=1; }
done
rm -rf "$snapshot" "$d"

[[ $fail -eq 0 ]] && echo "PASS flake-init" || { echo "FAIL flake-init" >&2; exit 1; }
