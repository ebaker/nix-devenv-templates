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

# The check.yml with-devenv matrix runs everything; compose runs in its own compose-runtime job, which needs Docker
# Read a job's matrix template list from inside that job's block (job keys sit at two-space indent)
job_matrix() { awk -v job="  $1:" '$0 == job { in_job = 1; next } in_job && /^  [^ ]/ { exit } in_job' .github/workflows/check.yml | sed -n 's/^ *template: \[\(.*\)\]$/\1/p' | sorted; }
matrix="$(job_matrix with-devenv)"
same "check.yml with-devenv matrix (plus compose-runtime)" "$(echo "$TEMPLATES $ADDONS $OVERLAYS" | sorted)" "$(echo "$matrix compose" | sorted)"

# Every standalone template except nix (Nix packaging by design) passes `make ci` without Nix: the
# check.yml without-nix job runs it with the official installers
same "check.yml without-nix matrix" "$(echo "$TEMPLATES" | sorted | grep -vx nix)" "$(job_matrix without-nix)"

# Every name the with-devenv-macos job runs is a registered template or add-on
macos="$(sed -n 's/^ *TEMPLATES: \(.*\)$/\1/p' .github/workflows/check.yml | sorted)"
extra="$(comm -13 <(echo "$TEMPLATES $ADDONS $OVERLAYS" | sorted) <(echo "$macos"))"
[[ -n "$macos" && -z "$extra" ]] || { echo "registry: check.yml with-devenv-macos TEMPLATES lists unknown names: ${extra:-none found}" >&2; fail=1; }

# tests/flake-init.sh initializes every standalone template
init="$(sed -n 's/^for t in \(.*\); do$/\1/p' tests/flake-init.sh | sorted)"
same "tests/flake-init.sh" "$(echo "$TEMPLATES" | sorted)" "$init"

[[ $fail -eq 0 ]] && echo "PASS registry" || exit 1
