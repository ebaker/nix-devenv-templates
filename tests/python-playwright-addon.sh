#!/usr/bin/env bash
# Test the Python Playwright add-on on top of a freshly initialized base project.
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
nix flake init -t "$root#python-playwright-addon" >/dev/null
for file in .envrc .gitignore README.md devenv.nix devenv.yaml; do
  cmp -s "$tmp/before/$file" "$file" || { echo "Python Playwright add-on changed existing $file" >&2; exit 1; }
done
for file in PYTHON-PLAYWRIGHT.md devenv.python-playwright.nix .python-playwright/.gitignore .python-playwright/pyproject.toml .python-playwright/uv.lock .python-playwright/tests/test_example.py .python-playwright/automation.py; do
  [[ -s "$file" ]] || { echo "Python Playwright add-on did not write $file" >&2; exit 1; }
done

awk '
  !inserted && $0 == "{" { print; print "  imports = [ ./devenv.python-playwright.nix ];"; inserted = 1; next }
  { print }
  END { if (!inserted) exit 1 }
' devenv.nix >devenv.nix.test
mv devenv.nix.test devenv.nix

if [[ "$mode" == check ]]; then
  "${devenv[@]}" info >/dev/null
  echo "PASS Python Playwright add-on evaluation and overlay initialization"
  exit 0
fi
if [[ "$mode" != test ]]; then echo "usage: tests/python-playwright-addon.sh [check|test]" >&2; exit 2; fi

git add -A
git -c user.name=test -c user.email=test@example.com commit -q --no-verify -m baseline
"${devenv[@]}" update
git add -A
git -c user.name=test -c user.email=test@example.com commit -q --no-verify -m locked
"${devenv[@]}" shell -- python-playwright sync --locked
if [[ "$(uname -s)" == Darwin ]]; then
  echo "Installing the pinned Chromium browser for macOS"
  "${devenv[@]}" shell -- python-playwright run playwright install chromium
fi
"${devenv[@]}" shell -- python-playwright run --locked pytest .python-playwright/tests
"${devenv[@]}" shell -- python-playwright run --locked python .python-playwright/automation.py

if [[ -n "$(git status --porcelain --untracked-files=all)" ]]; then
  git status --short >&2
  echo "FAIL: Python Playwright test modified tracked files or left untracked output" >&2
  exit 1
fi
echo "PASS Python Playwright overlay, browser test, and direct automation"
