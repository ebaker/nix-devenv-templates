#!/usr/bin/env sh
# Runs Godot in the WSL mount namespace when Docker Desktop exposes its large mount list.
# GODOT_TIMEOUT (seconds) bounds the run with GNU timeout, because a failed .NET load can hang
# silently. The headless import and export scripts set it (default 600); the editor and other
# interactive runs are unbounded unless you set it.
set -eu
dir="$(dirname "$0")"
bin="${GODOT_BIN:-godot}"
if [ -n "${GODOT_TIMEOUT:-}" ]; then
  if command -v timeout >/dev/null 2>&1; then
    timeout_command=timeout
  elif command -v gtimeout >/dev/null 2>&1; then
    timeout_command=gtimeout
  else
    echo "GODOT_TIMEOUT needs GNU timeout (timeout or gtimeout); install GNU coreutils or run inside devenv." >&2
    exit 2
  fi
  exec bash "$dir/wsl-mount-namespace.sh" "$timeout_command" --kill-after=5s "$GODOT_TIMEOUT" "$bin" "$@"
fi
exec bash "$dir/wsl-mount-namespace.sh" "$bin" "$@"
