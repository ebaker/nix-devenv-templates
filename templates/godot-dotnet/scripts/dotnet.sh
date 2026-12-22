#!/usr/bin/env sh
# Run .NET builds and tests with Docker Desktop's WSL mounts hidden when needed.
set -eu
dir="$(dirname "$0")"
exec bash "$dir/wsl-mount-namespace.sh" dotnet "$@"
