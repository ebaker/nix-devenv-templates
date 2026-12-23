#!/usr/bin/env bash
# Checks that every place a template is registered lists the same names (run by `make lint`).
# Env: TEMPLATES, ADDONS and OVERLAYS, the lists from the root Makefile.
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$root"
: "${TEMPLATES:?} ${ADDONS:?} ${OVERLAYS:?}"
fail=0

sorted() { tr ' ,' '\n\n' | sed '/^$/d' | sort; }
same() { # what expected actual
  [[ "$2" == "$3" ]] && return
  echo "registry: $1 differs from the root Makefile lists" >&2
  diff <(echo "$2") <(echo "$3") | sed -n 's/^</  missing: /p; s/^>/  extra:   /p' >&2 || true
  fail=1
}

# flake.nix templates (except the default picker) are the standalone templates and the add-ons
flake="$(nix eval --json .#templates --apply 'builtins.attrNames' | tr -d '[]"' | sorted | grep -vx default)"
same "flake.nix templates" "$(echo "$TEMPLATES $ADDONS" | sorted)" "$flake"

# The check.yml test matrix runs everything; compose runs in its own compose-runtime job, which needs Docker
matrix="$(sed -n 's/^ *template: \[\(.*\)\]$/\1/p' .github/workflows/check.yml | head -1 | sorted)"
same "check.yml test matrix (plus compose-runtime)" "$(echo "$TEMPLATES $ADDONS $OVERLAYS" | sorted)" "$(echo "$matrix compose" | sorted)"

# tests/flake-init.sh initializes every standalone template
init="$(sed -n 's/^for t in \(.*\); do$/\1/p' tests/flake-init.sh | sorted)"
same "tests/flake-init.sh" "$(echo "$TEMPLATES" | sorted)" "$init"

[[ $fail -eq 0 ]] && echo "PASS registry" || exit 1
