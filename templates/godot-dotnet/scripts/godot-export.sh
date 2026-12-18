#!/usr/bin/env sh
# Exports a preset headlessly: sh scripts/godot-export.sh "Windows Desktop" build/Game.exe
# Godot can crash on shutdown under software rendering, so success is judged by the output file
# and by ERROR lines in its log, not by its exit code.
set -u
preset="${1:?usage: godot-export.sh <preset> <output-file>}"
out="${2:?usage: godot-export.sh <preset> <output-file>}"
dir="$(dirname "$0")"

mkdir -p "$(dirname "$out")"
rm -f "$out"
log="$(mktemp)"
sh "$dir/godot.sh" --headless --path . --export-release "$preset" "$out" > "$log" 2>&1 || true
if grep -q '^ERROR:' "$log" || [ ! -f "$out" ]; then
  grep -E '^(ERROR|WARNING):' "$log" >&2
  echo "godot-export: export failed" >&2
  rm -f "$log"
  exit 1
fi
rm -f "$log"
echo "exported $out"
