#!/usr/bin/env bash
# Render .github/readme-banner.html to .github/readme-banner.png (1200x400 at 2x).
# Needs Nix and network access (Chromium and ImageMagick from nixpkgs, fonts from Google Fonts).
set -euo pipefail

dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

# Headless Chromium's viewport is shorter than its window, so render taller and crop.
nix shell nixpkgs#chromium -c chromium --headless=new --no-sandbox --hide-scrollbars \
  --default-background-color=00000000 --force-device-scale-factor=2 \
  --window-size=1200,600 --virtual-time-budget=8000 \
  --screenshot="$tmp/raw.png" "file://$dir/readme-banner.html" >/dev/null 2>&1
nix shell nixpkgs#imagemagick -c magick "$tmp/raw.png" -crop 2400x800+0+0 +repage -strip "$dir/readme-banner.png"
echo "wrote $dir/readme-banner.png"
