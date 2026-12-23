#!/usr/bin/env bash
# Test the shell-script add-on on top of a freshly initialized base project.
set -euo pipefail

mode="${1:-test}"
if [[ "$mode" != check && "$mode" != test ]]; then echo "usage: tests/shell-addon.sh [check|test]" >&2; exit 2; fi
read -ra devenv <<<"${DEVENV:-devenv}"
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
tmp="$(mktemp -d)"
project="$tmp/project"
mkdir -p "$project" "$tmp/before"
trap 'rm -rf "$tmp"' EXIT

cd "$project"
git init -q .
nix flake init -t "$root#base" >/dev/null
cp -R "$project/." "$tmp/before/"
git add -A
git -c user.name=test -c user.email=test@example.com commit -q --no-verify -m baseline

# Generate project locks before applying the add-on; overlays must not replace them.
if [[ "$mode" == test ]]; then
  cat >flake.nix <<'NIX'
{
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
  outputs = { nixpkgs }: { };
}
NIX
  git add flake.nix
  nix flake lock
  git add flake.nix flake.lock
  git -c user.name=test -c user.email=test@example.com commit -q --no-verify -m flake-lock
  "${devenv[@]}" update
  for file in flake.lock devenv.lock; do
    [[ -s "$file" ]] || { echo "base project did not generate $file" >&2; exit 1; }
    cp "$file" "$tmp/before/$file"
  done
  git add devenv.lock
  git -c user.name=test -c user.email=test@example.com commit -q --no-verify -m devenv-lock
fi

nix flake init -t "$root#shell-addon" >/dev/null
files=(.envrc .gitignore .gitattributes .editorconfig README.md AGENTS.md CLAUDE.md Makefile devenv.nix devenv.yaml .github/workflows/ci.yml)
if [[ "$mode" == test ]]; then files+=(flake.lock devenv.lock); fi
for file in "${files[@]}"; do
  cmp -s "$tmp/before/$file" "$file" || { echo "shell add-on changed existing $file" >&2; exit 1; }
done
[[ -s SHELL-SCRIPTS.md && -s devenv.shell-scripts.nix ]] || { echo "shell add-on files are missing" >&2; exit 1; }

awk '
  !inserted && $0 == "{" { print; print "  imports = [ ./devenv.shell-scripts.nix ];"; inserted = 1; next }
  { print }
  END { if (!inserted) exit 1 }
' devenv.nix >devenv.nix.test
mv devenv.nix.test devenv.nix

cat >scripts-posix.sh <<'SCRIPT'
#!/bin/sh
set -eu
printf '%s\n' "hello from sh"
SCRIPT
cat >scripts-bash.sh <<'SCRIPT'
#!/usr/bin/env bash
set -euo pipefail
names=(Ada Grace)
printf '%s\n' "${names[0]}"
SCRIPT

echo "== evaluate shell add-on and check installed tools"
"${devenv[@]}" info >/dev/null
if [[ "$mode" == check ]]; then
  echo "PASS shell add-on evaluation and overlay initialization"
  exit 0
fi

"${devenv[@]}" shell -- shellcheck --version
"${devenv[@]}" shell -- shfmt --version

echo "== lint POSIX sh and Bash fixtures"
"${devenv[@]}" shell -- shellcheck -s sh scripts-posix.sh
"${devenv[@]}" shell -- shellcheck -s bash scripts-bash.sh

# Deliberately introduce formatting drift, prove check mode catches it, then format and recheck.
printf '#!/bin/sh\nif true; then\necho formatted\nfi\n' >scripts-format.sh
if "${devenv[@]}" shell -- shfmt -d -i 2 -ci scripts-format.sh >/dev/null; then
  echo "shfmt unexpectedly accepted the unformatted fixture" >&2
  exit 1
fi
"${devenv[@]}" shell -- shfmt -w -i 2 -ci scripts-format.sh
"${devenv[@]}" shell -- shfmt -d -i 2 -ci scripts-posix.sh scripts-bash.sh scripts-format.sh

echo "PASS shell add-on overlay, ShellCheck and shfmt"
