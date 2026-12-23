#!/usr/bin/env sh
set -eu

script_dir="$(dirname "$0")"
log_file="$(mktemp)"
trap 'rm -f "$log_file"' EXIT HUP INT TERM

if command -v timeout >/dev/null 2>&1; then
  timeout_command=timeout
elif command -v gtimeout >/dev/null 2>&1; then
  timeout_command=gtimeout
else
  echo "Runtime smoke test requires GNU timeout (timeout or gtimeout); install GNU coreutils or run inside devenv." >&2
  exit 2
fi

set +e
# godot.sh adds no timeout of its own when GODOT_TIMEOUT is empty, so this is the only bound.
"$timeout_command" --kill-after=5s "${GODOT_TIMEOUT:-600}" env GODOT_TIMEOUT= sh "$script_dir/godot.sh" --headless --path . --script res://tests/runtime_smoke.gd >"$log_file" 2>&1
status=$?
set -e

cat "$log_file"
if grep -q 'ERROR:' "$log_file"; then
  echo "Runtime smoke test emitted Godot errors (Godot exit status: $status)." >&2
  exit 1
fi

if ! grep -q 'RUNTIME_SMOKE_PASS:' "$log_file"; then
  if [ "$status" -eq 124 ]; then
    echo "Runtime smoke test timed out after ${GODOT_TIMEOUT:-600} seconds." >&2
  fi
  echo "Runtime smoke test did not report its PASS marker (Godot exit status: $status)." >&2
  exit 1
fi
