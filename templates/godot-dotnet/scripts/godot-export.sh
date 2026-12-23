#!/usr/bin/env sh
# Exports a preset headlessly: sh scripts/godot-export.sh "Windows Desktop" build/Game.exe
# Godot can crash on shutdown under software rendering, so success is judged by the output file
# and by ERROR lines in its log, not by its exit code. GODOT_TIMEOUT bounds the run (default 600 seconds).
# Exporting restores packages.lock.json for the export RID; the committed lockfile is put back afterwards.
set -u
preset="${1:?usage: godot-export.sh <preset> <output-file>}"
out="${2:?usage: godot-export.sh <preset> <output-file>}"
dir="$(dirname "$0")"

mkdir -p "$(dirname "$out")"
rm -f "$out"
log="$(mktemp)"
lock_backup=""
if [ -f packages.lock.json ]; then
  lock_backup="$(mktemp)"
  cp packages.lock.json "$lock_backup"
fi
cleanup() {
  if [ -n "$lock_backup" ]; then
    cmp -s "$lock_backup" packages.lock.json || cp "$lock_backup" packages.lock.json
    rm -f "$lock_backup"
  fi
  rm -f "$log"
}
trap cleanup EXIT
trap 'exit 130' HUP INT TERM

GODOT_TIMEOUT="${GODOT_TIMEOUT:-600}" sh "$dir/godot.sh" --headless --path . --export-release "$preset" "$out" > "$log" 2>&1
if grep -q '^ERROR:' "$log" || [ ! -f "$out" ]; then
  grep -E '^(ERROR|WARNING):' "$log" >&2
  echo "godot-export: export failed" >&2
  exit 1
fi
echo "exported $out"
