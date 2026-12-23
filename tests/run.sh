#!/usr/bin/env bash
# Runs a template's real workflow in a temp copy, inside its dev shell: format, lint, build, test (and, for Godot, three exports).
# Also fails if formatting changed any file, so templates must ship already formatted.
# Usage: tests/run.sh <template> (DEVENV overrides the devenv command)
set -euo pipefail
t="${1:?usage: tests/run.sh <template>}"
read -ra devenv <<<"${DEVENV:-devenv}"
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
if [[ "$t" == secrets-sops-addon ]]; then
  exec "$root/tests/secrets-sops-addon.sh" test
fi
if [[ "$t" == typescript-playwright-addon ]]; then
  exec "$root/tests/typescript-playwright-addon.sh" test
fi
if [[ "$t" == python-playwright-addon ]]; then
  exec "$root/tests/python-playwright-addon.sh" test
fi
if [[ "$t" == shell-addon ]]; then
  exec "$root/tests/shell-addon.sh" test
fi
if [[ "$t" == overlay-* ]]; then
  exec "$root/tests/overlays.sh" "${t#overlay-}" test
fi
tmp="$(mktemp -d)"
tmp_home=""
nextjs_project="template-test-nextjs-$$"
nextjs_started=0
docker_context="${DOCKER_TEST_CONTEXT:-default}"
devenv_prefix=(env)
if [[ "$t" == godot-dotnet ]]; then
  tmp_home="$(mktemp -d)"
  mkdir -p "$tmp_home/.config" "$tmp_home/.local/share"
  devenv_prefix=(env "HOME=$tmp_home" "XDG_CONFIG_HOME=$tmp_home/.config" "XDG_DATA_HOME=$tmp_home/.local/share")
fi
commit_if_changed() {
  git add -A
  if ! git diff --cached --quiet; then
    git -c user.name=test -c user.email=test@example.com commit -q --no-verify -m "$1"
  fi
}
cleanup() {
  local status=$?
  trap - EXIT
  if [[ "$t" == typescript-nextjs && "$nextjs_started" == 1 ]]; then
    DOCKER_CONTEXT="$docker_context" "${devenv[@]}" shell -- docker --context "$docker_context" compose \
      --project-directory "$tmp" \
      --file "$tmp/compose.yaml" \
      --project-name "$nextjs_project" \
      down --volumes --remove-orphans >/dev/null 2>&1 || true
  fi
  rm -rf "$tmp"
  if [[ -n "$tmp_home" ]]; then
    rm -rf "$tmp_home"
  fi
  exit "$status"
}
trap cleanup EXIT

# Initialise like a user does: nix flake init drops executable bits, so scripts must not rely on them.
# (It only sees git-tracked files: git add new files first.)
cd "$tmp"
git init -q .
nix flake init -t "$root#$t" >/dev/null
commit_if_changed "chore: initialize project from template"

if [[ "$t" == typescript-nextjs || "$t" == typescript-vite ]]; then
  echo "== make bootstrap (scaffolds with the current framework CLI; needs network)"
  "${devenv[@]}" shell -- make bootstrap
  commit_if_changed "chore: bootstrap the app"
fi

if [[ "$t" == nix ]]; then
  echo "== make init (create generated project lockfiles)"
  "${devenv[@]}" shell -- make init
  commit_if_changed "chore: create lockfiles"
else
  echo "== devenv update (create generated project lockfile)"
  "${devenv[@]}" update
  commit_if_changed "chore: create lockfile"
fi

case "$t" in
  base) steps="hooks format ci" ;;
  nix) steps="ci build" ;;
  compose) steps="ci" ;;
  python) steps="format ci" ;;
  typescript) steps="install format ci" ;;
  typescript-vite) steps="install format ci" ;;
  typescript-nextjs) steps="install format ci" ;;
  rust) steps="format ci" ;;
  godot-dotnet) steps="format ci" ;;
  *) echo "unknown template: $t" >&2; exit 2 ;;
esac

echo "== $t: make $steps"
"${devenv_prefix[@]}" "${devenv[@]}" shell -- make $steps

echo "== commit messages: the convco commit-msg hook and make commit-check"
test_commit() { git -c user.name=test -c user.email=test@example.com commit -q --allow-empty -m "$1"; }
if test_commit "not a conventional message" 2>/dev/null; then
  echo "FAIL: the commit-msg hook accepted a non-conventional message" >&2
  exit 1
fi
test_commit "test: check the commit-msg hook"
"${devenv[@]}" shell -- make commit-check RANGE=HEAD

if [[ "$t" == typescript-nextjs ]]; then
  if [[ "${SKIP_DOCKER:-0}" == 1 ]]; then
    echo "== skipping optional Next.js Docker integration test (SKIP_DOCKER=1)"
  elif DOCKER_CONTEXT="$docker_context" "${devenv[@]}" shell -- docker --context "$docker_context" info >/dev/null 2>&1; then
    echo "== make test-db (isolated Compose project)"
    nextjs_started=1
    DOCKER_CONTEXT="$docker_context" COMPOSE_FILE="$tmp/compose.yaml" COMPOSE_PROJECT_NAME="$nextjs_project" \
      "${devenv[@]}" shell -- make test-db
  else
    echo "== skipping make test-db: local Docker daemon unavailable"
  fi
fi

if [[ "$t" == compose ]]; then
  if [[ "${SKIP_DOCKER:-0}" == 1 && "${REQUIRE_DOCKER:-0}" != 1 ]]; then
    echo "== skipping optional Compose runtime test (SKIP_DOCKER=1)"
  else
    echo "== make test-runtime (isolated Compose project, context $docker_context)"
    REQUIRE_DOCKER="${REQUIRE_DOCKER:-0}" DOCKER_TEST_CONTEXT="$docker_context" \
      "${devenv[@]}" shell -- make test-runtime
  fi
fi

if [[ "$t" == nix && "${RUN_NIXOS_VM:-0}" == 1 ]]; then
  echo "== make test-vm (Linux NixOS VM integration test)"
  "${devenv[@]}" shell -- make test-vm
fi

if [[ "$t" == godot-dotnet ]]; then
  for pair in "Windows Desktop:build/Game.exe" "Linux:build/Game.x86_64" "macOS:build/Game.zip"; do
    preset="${pair%%:*}"
    out="${pair#*:}"
    echo "== export $preset"
    "${devenv_prefix[@]}" "${devenv[@]}" shell -- make godot-export PRESET="$preset" OUT="$out"
    [[ -f "$tmp/$out" ]] || { echo "missing $out" >&2; exit 1; }
    # scripts/godot-export.sh must put the committed lockfile back after the RID-specific restore.
    git diff --quiet -- packages.lock.json || { echo "godot-export left packages.lock.json modified" >&2; exit 1; }
  done
fi

if [[ "$t" == compose || "$t" == typescript-nextjs ]]; then
  echo "== skipping generic clean; test cleanup is scoped to its disposable project"
else
  echo "== make clean"
  "${devenv_prefix[@]}" "${devenv[@]}" shell -- make clean
fi

if [[ -n "$(git status --porcelain --untracked-files=all)" ]]; then
  git status --short >&2
  echo "FAIL: template test modified tracked files or left untracked output" >&2
  exit 1
fi
echo "PASS $t"
