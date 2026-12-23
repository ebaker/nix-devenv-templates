#!/usr/bin/env sh
# Imports assets into .godot/ (needed on a fresh checkout before running or exporting).
# Godot can crash on shutdown under software rendering, so success is judged by ERROR lines
# in its log, not by its exit code. GODOT_TIMEOUT bounds the run (default 600 seconds).
set -u
dir="$(dirname "$0")"
limit="${GODOT_TIMEOUT:-600}"

log="$(mktemp)"
trap 'rm -f "$log"' EXIT
GODOT_TIMEOUT="$limit" sh "$dir/godot.sh" --headless --path . --import > "$log" 2>&1
status=$?
if [ "$status" -eq 124 ] || [ "$status" -eq 137 ]; then
  echo "godot-import: timed out after $limit seconds" >&2
  exit 1
fi
if grep -q '^ERROR:' "$log"; then
  grep -E '^(ERROR|WARNING):' "$log" >&2
  echo "godot-import: import failed (Godot exit status: $status)" >&2
  exit 1
fi
echo "imported assets"
