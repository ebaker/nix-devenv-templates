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
# Read a job's matrix template list from inside that job's block (job keys sit at two-space indent)
job_matrix() { awk -v job="  $1:" '$0 == job { in_job = 1; next } in_job && /^  [^ ]/ { exit } in_job' .github/workflows/check.yml | sed -n 's/^ *template: \[\(.*\)\]$/\1/p' | sorted; }
matrix="$(job_matrix test)"
same "check.yml test matrix (plus compose-runtime)" "$(echo "$TEMPLATES $ADDONS $OVERLAYS" | sorted)" "$(echo "$matrix compose" | sorted)"

# Every standalone template except nix (Nix packaging by design) passes `make ci` without devenv:
# tests/plain.sh has a case for it, and CI runs it in the plain job (tools from Nix standing in for a
# system install) or the native job (the regular installers)
plain_expected="$(echo "$TEMPLATES" | sorted | grep -vx nix)"
same "check.yml plain and native matrices" "$plain_expected" "$(printf '%s\n%s\n' "$(job_matrix plain)" "$(job_matrix native)" | sort -u)"
plain_cases="$(sed -n 's/^  \([a-z|][a-z| -]*\))\( .*\)\{0,1\}$/\1/p' tests/plain.sh | tr -d ' ' | tr '|' '\n' | sorted)"
same "tests/plain.sh cases" "$plain_expected" "$plain_cases"

# tests/flake-init.sh initializes every standalone template
init="$(sed -n 's/^for t in \(.*\); do$/\1/p' tests/flake-init.sh | sorted)"
same "tests/flake-init.sh" "$(echo "$TEMPLATES" | sorted)" "$init"

[[ $fail -eq 0 ]] && echo "PASS registry" || exit 1
