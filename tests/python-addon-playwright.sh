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
nix flake init -t "$root#python-addon-playwright" >/dev/null
for file in .envrc .gitignore README.md devenv.nix devenv.yaml; do
  cmp -s "$tmp/before/$file" "$file" || { echo "Python Playwright add-on changed existing $file" >&2; exit 1; }
done
for file in PLAYWRIGHT-PYTHON.md devenv.playwright-python.nix .playwright-python/.gitignore .playwright-python/pyproject.toml .playwright-python/uv.lock .playwright-python/tests/test_example.py .playwright-python/automation.py; do
  [[ -s "$file" ]] || { echo "Python Playwright add-on did not write $file" >&2; exit 1; }
done

awk '
  !inserted && $0 == "{" { print; print "  imports = [ ./devenv.playwright-python.nix ];"; inserted = 1; next }
  { print }
  END { if (!inserted) exit 1 }
' devenv.nix >devenv.nix.test
mv devenv.nix.test devenv.nix

if [[ "$mode" == check ]]; then
  "${devenv[@]}" info >/dev/null
  echo "PASS Python Playwright add-on evaluation and overlay initialization"
  exit 0
fi
if [[ "$mode" != test ]]; then echo "usage: tests/python-addon-playwright.sh [check|test]" >&2; exit 2; fi

git add -A
git -c user.name=test -c user.email=test@example.com commit -q --no-verify -m baseline
"${devenv[@]}" update
git add -A
git -c user.name=test -c user.email=test@example.com commit -q --no-verify -m locked
"${devenv[@]}" shell -- uv sync --locked --project .playwright-python
if [[ "$(uname -s)" == Darwin ]]; then
  echo "Installing the pinned Chromium browser for macOS"
  "${devenv[@]}" shell -- uv run --project .playwright-python playwright install chromium
fi
"${devenv[@]}" shell -- uv run --locked --project .playwright-python pytest .playwright-python/tests
"${devenv[@]}" shell -- uv run --locked --project .playwright-python python .playwright-python/automation.py

if [[ -n "$(git status --porcelain --untracked-files=all)" ]]; then
  git status --short >&2
  echo "FAIL: Python Playwright test modified tracked files or left untracked output" >&2
  exit 1
fi
echo "PASS Python Playwright overlay, browser test, and direct automation"
