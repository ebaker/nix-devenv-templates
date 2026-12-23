#!/usr/bin/env bash
# Tests add-ons layered onto a real host project, to catch collisions between them and the host's devenv settings.
#   python-playwright: the python template plus the Python Playwright add-on
#   playwright-both:   base plus both Playwright add-ons
# Usage: tests/overlays.sh <python-playwright|playwright-both> [check|test] (DEVENV overrides the devenv command)
set -euo pipefail

name="${1:?usage: tests/overlays.sh <python-playwright|playwright-both> [check|test]}"
mode="${2:-test}"
read -ra devenv <<<"${DEVENV:-devenv}"
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
case "$name" in
  python-playwright) host=python addons=(python-addon-playwright) modules=(devenv.playwright-python.nix) ;;
  playwright-both) host=base addons=(typescript-addon-playwright python-addon-playwright) modules=(devenv.playwright.nix devenv.playwright-python.nix) ;;
  *) echo "unknown overlay: $name" >&2; exit 2 ;;
esac
[[ "$mode" == check || "$mode" == test ]] || { echo "usage: tests/overlays.sh <name> [check|test]" >&2; exit 2; }

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
cd "$tmp"
git init -q .
nix flake init -t "$root#$host" >/dev/null
for addon in "${addons[@]}"; do nix flake init -t "$root#$addon" >/dev/null; done

imports="${modules[*]/#/./}"
awk -v imports="$imports" '
  !inserted && $0 == "{" { print; print "  imports = [ " imports " ];"; inserted = 1; next }
  { print }
  END { if (!inserted) exit 1 }
' devenv.nix >devenv.nix.test
mv devenv.nix.test devenv.nix

if [[ "$host" == python ]]; then
  # What PLAYWRIGHT-PYTHON.md asks a Python host to do: the host's ty cannot see the add-on's packages
  printf '\n[tool.ty.src]\nexclude = [".playwright-python"]\n' >>pyproject.toml
fi

if [[ "$mode" == check ]]; then
  "${devenv[@]}" info >/dev/null
  echo "PASS overlay $name evaluation"
  exit 0
fi

commit() {
  git add -A
  git -c user.name=test -c user.email=test@example.com commit -q --no-verify -m "$1"
}
in_shell() { "${devenv[@]}" shell -- "$@"; }
commit baseline
"${devenv[@]}" update
commit locked

if [[ "$host" == python ]]; then
  echo "== host: make ci"
  in_shell make ci
fi

for addon in "${addons[@]}"; do
  echo "== add-on: $addon"
  case "$addon" in
    typescript-addon-playwright)
      # The add-on ships no package lock: the user installs once and commits the generated one
      in_shell npm --prefix .playwright install --no-audit --no-fund
      commit npm-lock
      in_shell npm --prefix .playwright ci --no-audit --no-fund
      [[ "$(uname -s)" == Darwin ]] && in_shell npm --prefix .playwright exec -- playwright install chromium
      in_shell npm --prefix .playwright run typecheck
      in_shell npm --prefix .playwright test
      in_shell npm --prefix .playwright run automation
      ;;
    python-addon-playwright)
      in_shell playwright-python sync --locked
      [[ "$(uname -s)" == Darwin ]] && in_shell playwright-python run playwright install chromium
      in_shell playwright-python run --locked pytest .playwright-python/tests
      in_shell playwright-python run --locked python .playwright-python/automation.py
      # The add-on must use its own venv, never the host's
      [[ -x .playwright-python/.venv/bin/python ]] || { echo "add-on did not create .playwright-python/.venv" >&2; exit 1; }
      if [[ "$host" == python ]] && in_shell python -c "import playwright" 2>/dev/null; then
        echo "FAIL: the add-on installed Playwright into the host venv" >&2
        exit 1
      fi
      ;;
  esac
done

if [[ "$host" == python ]]; then
  echo "== host again: the add-on must not have changed the host's environment"
  in_shell make ci
  in_shell make clean
fi

if [[ -n "$(git status --porcelain --untracked-files=all)" ]]; then
  git status --short >&2
  echo "FAIL: overlay $name modified tracked files or left untracked output" >&2
  exit 1
fi
echo "PASS overlay $name"
