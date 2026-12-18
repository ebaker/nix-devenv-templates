#!/usr/bin/env sh
# Runs Godot: $GODOT_BIN (set by the devenv shell), or `godot` from your PATH.
# Uses `timeout` when it exists, because a failed .NET load makes Godot hang silently.
set -eu
bin="${GODOT_BIN:-godot}"
if command -v timeout >/dev/null 2>&1; then
  exec timeout "${GODOT_TIMEOUT:-600}" "$bin" "$@"
fi
exec "$bin" "$@"
