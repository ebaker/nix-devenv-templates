#!/usr/bin/env bash
# Checks that tool versions agree between devenv.nix, the ecosystem version files and the other
# places that name them (run by `make lint`). Plain grep/sed, macOS bash 3.2 compatible.
# Usage: tests/versions.sh [--nix]
#   --nix also compares the majors with the packages in the templates' Nix input (needs network).
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$root"
t=templates
fail=0

# first <regex> <file>: the first match of an extended regex in a file (empty if none)
first() { grep -oE "$1" "$2" | head -1 || true; }
# expect <what> <expected> <actual>
expect() {
  [[ -n "$2" && "$2" == "$3" ]] && return
  echo "versions: $1: expected '$2', found '$3'" >&2
  fail=1
}
# all_match <what> <expected> <file> <regex> <sed-to-version>: every match in the file must agree
all_match() {
  local found
  found="$(grep -oE "$4" "$3" | sed -E "$5" | sort -u || true)"
  expect "$1" "$2" "$found"
}

# Python: devenv.nix python3NN -> 3.NN
py="$(first 'pkgs\.python3[0-9]+' $t/python/devenv.nix | sed -E 's/pkgs\.python3([0-9]+)/3.\1/')"
[[ -n "$py" ]] || { echo "versions: no pkgs.python3NN in $t/python/devenv.nix" >&2; fail=1; }
expect "python/.python-version" "$py" "$(tr -d '[:space:]' <$t/python/.python-version)"
expect "python/pyproject.toml requires-python" ">=$py" "$(sed -nE 's/^requires-python = "(.*)"$/\1/p' $t/python/pyproject.toml)"
all_match "tests/plain.sh Python" "$py" tests/plain.sh 'nixpkgs#python3[0-9]+' 's/.*python3([0-9]+)/3.\1/'

# Node: devenv.nix nodejs_NN in every Node template -> .nvmrc NN
node="$(first 'pkgs\.nodejs_[0-9]+' $t/typescript/devenv.nix | sed -E 's/.*_//')"
[[ -n "$node" ]] || { echo "versions: no pkgs.nodejs_NN in $t/typescript/devenv.nix" >&2; fail=1; }
for d in typescript typescript-vite typescript-nextjs; do
  all_match "$d/devenv.nix Node" "$node" $t/$d/devenv.nix 'pkgs\.nodejs_[0-9]+' 's/.*_//'
  expect "$d/.nvmrc" "$node" "$(tr -d '[:space:]' <$t/$d/.nvmrc)"
done
all_match "typescript-addon-playwright Node" "$node" $t/typescript-addon-playwright/devenv.playwright.nix 'pkgs\.nodejs_[0-9]+' 's/.*_//'
expect "typescript/package.json engines.node" ">=$node" "$(sed -nE 's/^ *"node": "(.*)"$/\1/p' $t/typescript/package.json)"
all_match "typescript-nextjs/Dockerfile FROM node" "$node" $t/typescript-nextjs/Dockerfile '^FROM node:[0-9]+' 's/.*node://'
all_match "tests/plain.sh Node" "$node" tests/plain.sh '#nodejs_[0-9]+' 's/.*_//'

# pnpm: the devEngines range in typescript/package.json is the reference; bootstraps write the same one
range="$(sed -nE '/"devEngines"/,/}/s/.*"version": "([^"]*)".*/\1/p' $t/typescript/package.json)"
pnpm="$(echo "$range" | sed -nE 's/^>=([0-9]+)\.0\.0 <([0-9]+)\.0\.0$/\1/p')"
[[ -n "$pnpm" && "$range" == ">=$pnpm.0.0 <$((pnpm + 1)).0.0" ]] || {
  echo "versions: typescript/package.json devEngines.packageManager.version must be '>=N.0.0 <N+1.0.0', found '$range'" >&2
  fail=1
}
for d in typescript-vite typescript-nextjs; do
  expect "$d/scripts/bootstrap.mjs pnpm range" "$range" "$(grep -oE 'version: ">=[0-9.]+ <[0-9.]+"' $t/$d/scripts/bootstrap.mjs | sed -E 's/version: "(.*)"/\1/')"
done
# The README "Without devenv" install sentence: "Node NN and pnpm NN"
for d in typescript typescript-vite typescript-nextjs; do
  all_match "$d/README.md \"Node N and pnpm N\"" "$node $pnpm" $t/$d/README.md 'Node [0-9]+ and pnpm [0-9]+' 's/Node ([0-9]+) and pnpm ([0-9]+)/\1 \2/'
done
all_match "check.yml native job pnpm" "$pnpm" .github/workflows/check.yml 'pnpm@[0-9]+' 's/pnpm@//'

# Rust: devenv uses the nixpkgs stable toolchain, so rust-toolchain.toml names the stable channel
expect "rust/rust-toolchain.toml channel" "stable" "$(sed -nE 's/^channel = "(.*)"$/\1/p' $t/rust/rust-toolchain.toml)"
if grep -qE 'languages\.rust\.(channel|version|toolchainFile)' $t/rust/devenv.nix; then
  echo "versions: rust/devenv.nix sets a channel, version or toolchainFile; update rust-toolchain.toml and this check" >&2
  fail=1
fi

# .NET and Godot: devenv.nix dotnet-sdk_NN -> global.json NN.0.x; Godot attribute matches tests/plain.sh
dotnet="$(first 'pkgs\.dotnet-sdk_[0-9]+' $t/godot-dotnet/devenv.nix | sed -E 's/.*_//')"
expect "godot-dotnet/global.json SDK major" "$dotnet" "$(sed -nE 's/^ *"version": "([0-9]+)\..*/\1/p' $t/godot-dotnet/global.json)"
all_match "tests/plain.sh .NET SDK" "$dotnet" tests/plain.sh 'dotnet-sdk_[0-9]+' 's/.*_//'
godot="$(first 'pkgs\.godot_[0-9_]+-mono' $t/godot-dotnet/devenv.nix | sed -E 's/pkgs\.//')"
all_match "tests/plain.sh Godot" "$godot" tests/plain.sh 'godot_[0-9_]+-mono' 's/.*#//'

if [[ "${1:-}" == --nix ]]; then
  rolling=github:cachix/devenv-nixpkgs/rolling
  major() { nix eval --raw "$1.version" | sed -E 's/^([0-9]+)\..*/\1/'; }
  expect "Nix python3${py#3.} version" "$py" "$(nix eval --raw "$rolling#python3${py#3.}.version" | sed -E 's/^([0-9]+\.[0-9]+).*/\1/')"
  expect "Nix nodejs_$node major" "$node" "$(major "$rolling#nodejs_$node")"
  expect "Nix pnpm major (must be inside the devEngines range)" "$pnpm" "$(major "$rolling#pnpm")"
  expect "Nix dotnet-sdk_$dotnet major" "$dotnet" "$(major "github:NixOS/nixpkgs/nixpkgs-unstable#dotnet-sdk_$dotnet")"
fi

[[ $fail -eq 0 ]] && echo "PASS versions" || exit 1
