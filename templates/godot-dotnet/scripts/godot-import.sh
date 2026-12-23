#!/usr/bin/env sh
# Imports assets into .godot/ (needed on a fresh checkout before running or exporting).
# Godot can crash on shutdown under software rendering, so success is judged by ERROR lines
# in its log and by the imported files themselves, not by its exit code.
# GODOT_TIMEOUT bounds the run (default 600 seconds).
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
# Godot 4.8 shutdown race (seen on macOS and Linux CI after a fresh build): a deferred script-doc call runs after
# the editor is freed, logs this ERROR from is_cmdline_mode() and crashes. The editor is only freed
# once the import is done, and the check below confirms the imported files. Fixed upstream in
# godotengine/godot#126531 (4.9, marked for 4.8 cherry-pick); remove this once nixpkgs has it.
errors="$(awk '
  /^ERROR:/ { if (pending != "") print pending; pending = $0; next }
  pending != "" { if ($0 !~ /^ *at: is_cmdline_mode \(/) print pending; pending = "" }
  END { if (pending != "") print pending }
' "$log")"
if [ -n "$errors" ]; then
  grep -E '^(ERROR|WARNING):' "$log" >&2
  echo "godot-import: import failed (Godot exit status: $status); last lines of its log:" >&2
  tail -n 40 "$log" >&2
  exit 1
fi

# Every asset's .import file lists its imported files (dest_files); each one must exist.
dests="$(find . -name '*.import' -not -path './.godot/*' -not -path './build/*' -exec sed -n 's/^dest_files=//p' {} + | grep -oE 'res://[^"]+')"
missing="$(printf '%s\n' "$dests" | while IFS= read -r dest; do
  [ -z "$dest" ] || [ -f "./${dest#res://}" ] || echo "$dest"
done)"
if [ -n "$missing" ]; then
  printf '%s\n' "$missing" | sed 's/^/godot-import: missing imported file /' >&2
  echo "godot-import: import failed (Godot exit status: $status)" >&2
  exit 1
fi
if grep -q '^ERROR:' "$log"; then
  echo "godot-import: ignored Godot's known shutdown crash (godotengine/godot#126531); imported files are present" >&2
fi
echo "imported assets ($(printf '%s\n' "$dests" | grep -c .) files)"
