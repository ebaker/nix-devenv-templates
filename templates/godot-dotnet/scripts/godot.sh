#!/usr/bin/env sh
# Runs Godot in the WSL mount namespace when Docker Desktop exposes its large mount list.
# Uses `timeout` when available, because a failed .NET load can hang silently.
set -eu
dir="$(dirname "$0")"
bin="${GODOT_BIN:-godot}"
if command -v timeout >/dev/null 2>&1; then
  exec bash "$dir/wsl-mount-namespace.sh" timeout "${GODOT_TIMEOUT:-600}" "$bin" "$@"
fi
exec bash "$dir/wsl-mount-namespace.sh" "$bin" "$@"
