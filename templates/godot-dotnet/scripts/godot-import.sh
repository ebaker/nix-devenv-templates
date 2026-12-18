#!/usr/bin/env sh
# Imports assets into .godot/ (needed on a fresh checkout before running or exporting).
# Godot may crash on shutdown under software rendering, so its exit code is ignored.
dir="$(dirname "$0")"
sh "$dir/godot.sh" --headless --path . --import || true
