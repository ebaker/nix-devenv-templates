#!/usr/bin/env bash
# Test the Playwright add-on on top of a freshly initialized base project.
set -euo pipefail

mode="${1:-test}"
read -ra devenv <<<"${DEVENV:-devenv}"
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
tmp="$(mktemp -d)"
project="$tmp/project"
mkdir -p "$project" "$tmp/before"
trap 'rm -rf "$tmp"' EXIT

cd "$project"
git init -q .
nix flake init -t "$root#base" >/dev/null
for file in .envrc .gitignore README.md devenv.nix devenv.yaml; do cp "$file" "$tmp/before/$file"; done
nix flake init -t "$root#typescript-playwright-addon" >/dev/null
for file in .envrc .gitignore README.md devenv.nix devenv.yaml; do
  cmp -s "$tmp/before/$file" "$file" || { echo "Playwright add-on changed existing $file" >&2; exit 1; }
done
for file in TYPESCRIPT-PLAYWRIGHT.md devenv.typescript-playwright.nix .typescript-playwright/.gitignore .typescript-playwright/package.json .typescript-playwright/playwright.config.ts .typescript-playwright/tsconfig.json .typescript-playwright/tests/example.spec.ts .typescript-playwright/automation.mjs; do
  [[ -s "$file" ]] || { echo "Playwright add-on did not write $file" >&2; exit 1; }
done

awk '
  !inserted && $0 == "{" { print; print "  imports = [ ./devenv.typescript-playwright.nix ];"; inserted = 1; next }
  { print }
  END { if (!inserted) exit 1 }
' devenv.nix >devenv.nix.test
mv devenv.nix.test devenv.nix

if [[ "$mode" == check ]]; then
  "${devenv[@]}" info >/dev/null
  echo "PASS Playwright add-on evaluation and overlay initialization"
  exit 0
fi
if [[ "$mode" != test ]]; then echo "usage: tests/typescript-playwright-addon.sh [check|test]" >&2; exit 2; fi

git add -A
git -c user.name=test -c user.email=test@example.com commit -q --no-verify -m baseline
"${devenv[@]}" update
git add -A
git -c user.name=test -c user.email=test@example.com commit -q --no-verify -m locked
"${devenv[@]}" shell -- npm --prefix .typescript-playwright install --no-audit --no-fund
"${devenv[@]}" shell -- npm --prefix .typescript-playwright ci --no-audit --no-fund
if [[ "$(uname -s)" == Darwin ]]; then
  echo "Installing the pinned Chromium browser for macOS"
  "${devenv[@]}" shell -- npm --prefix .typescript-playwright exec -- playwright install chromium
fi
"${devenv[@]}" shell -- npm --prefix .typescript-playwright run typecheck
"${devenv[@]}" shell -- npm --prefix .typescript-playwright test
"${devenv[@]}" shell -- npm --prefix .typescript-playwright run automation
echo "PASS Playwright overlay, browser test, and direct automation"
