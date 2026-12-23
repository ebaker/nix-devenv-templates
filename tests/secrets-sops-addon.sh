#!/usr/bin/env bash
# Test the secrets add-on on top of a freshly initialized base project.
set -euo pipefail

mode="${1:-test}"
read -ra devenv <<<"${DEVENV:-devenv}"
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
tmp="$(mktemp -d)"
project="$tmp/project"
mkdir -p "$project" "$tmp/before"
trap 'rm -rf "$tmp"' EXIT

cd "$project"
git init -q .
# CI runners have no global git identity; the hook tests below commit with hooks enabled
git config user.name test
git config user.email test@example.com
nix flake init -t "$root#base" >/dev/null

# Applying the add-on must leave shared project files intact.
for file in .envrc .gitignore README.md devenv.nix devenv.yaml; do
  cp "$file" "$tmp/before/$file"
done
nix flake init -t "$root#secrets-sops-addon" >/dev/null
for file in .envrc .gitignore README.md devenv.nix devenv.yaml; do
  cmp -s "$tmp/before/$file" "$file" || {
    echo "secrets add-on changed existing $file" >&2
    exit 1
  }
done
for file in .sops.yaml devenv.secrets-sops.nix secrets.example.yaml secrets-sops.gitignore SECRETS-SOPS.md; do
  [[ -s "$file" ]] || { echo "secrets add-on did not write $file" >&2; exit 1; }
done

# Simulate the documented one-line import in the existing devenv.nix.
awk '
  !inserted && $0 == "{" { print; print "  imports = [ ./devenv.secrets-sops.nix ];"; inserted = 1; next }
  { print }
  END { if (!inserted) exit 1 }
' devenv.nix >devenv.nix.test
mv devenv.nix.test devenv.nix

if [[ "$mode" == check ]]; then
  "${devenv[@]}" info >/dev/null
  echo "PASS secrets add-on evaluation and overlay initialization"
  exit 0
fi
if [[ "$mode" != test ]]; then
  echo "usage: tests/secrets-sops-addon.sh [check|test]" >&2
  exit 2
fi

git add -A
git -c user.name=test -c user.email=test@example.com commit -q --no-verify -m baseline
"${devenv[@]}" update
git add -A
git -c user.name=test -c user.email=test@example.com commit -q --no-verify -m locked

SECRETS_TEST_DIR="$tmp" "${devenv[@]}" shell -- bash -s <<'TEST'
set -euo pipefail

# All test identities live outside the disposable project directory.
age-keygen -o "$SECRETS_TEST_DIR/primary-key.txt" >/dev/null 2>&1
age-keygen -o "$SECRETS_TEST_DIR/backup-key.txt" >/dev/null 2>&1
primary="$(age-keygen -y "$SECRETS_TEST_DIR/primary-key.txt")"
backup="$(age-keygen -y "$SECRETS_TEST_DIR/backup-key.txt")"
sed \
  -e "s/AGE_RECIPIENT_PRIMARY/$primary/" \
  -e "s/AGE_RECIPIENT_OFFLINE_BACKUP/$backup/" \
  .sops.yaml >.sops.yaml.test
mv .sops.yaml.test .sops.yaml

# The documented example is intentionally plaintext and must be excluded by the hook.
printf '\nHOOK_EXAMPLE: harmless-example-value\n' >>secrets.example.yaml
git add secrets.example.yaml
git commit -q -m 'test: allow plaintext example values'

printf 'APP_TEST_TOKEN: harmless-test-value\n' >secrets.yaml
git add secrets.yaml
if git commit -q -m 'test: reject plaintext test secret' >"$SECRETS_TEST_DIR/plaintext-hook.log" 2>&1; then
  echo "FAIL: staged plaintext secret passed the Git hook" >&2
  exit 1
fi
if ! grep -Fq 'is not SOPS-encrypted' "$SECRETS_TEST_DIR/plaintext-hook.log"; then
  echo "FAIL: plaintext commit failed for a reason other than the SOPS hook" >&2
  cat "$SECRETS_TEST_DIR/plaintext-hook.log" >&2
  exit 1
fi

export SOPS_AGE_KEY_FILE="$SECRETS_TEST_DIR/primary-key.txt"
unset APP_TEST_TOKEN
sops encrypt -i secrets.yaml
if grep -Fq 'harmless-test-value' secrets.yaml; then
  echo "FAIL: encrypted file still contains the test plaintext" >&2
  exit 1
fi
git add secrets.yaml
git commit -q -m 'test: commit encrypted test secret'

# Files in a secrets/ directory are checked by the hook and encryptable by the .sops.yaml rule.
mkdir -p secrets
printf 'APP_DIR_TOKEN: harmless-dir-value\n' >secrets/app.yaml
git add secrets/app.yaml
if git commit -q -m 'test: reject plaintext secrets/ file' >"$SECRETS_TEST_DIR/plaintext-dir-hook.log" 2>&1; then
  echo "FAIL: staged plaintext secrets/app.yaml passed the Git hook" >&2
  exit 1
fi
if ! grep -Fq 'secrets/app.yaml is not SOPS-encrypted' "$SECRETS_TEST_DIR/plaintext-dir-hook.log"; then
  echo "FAIL: plaintext secrets/app.yaml commit failed for a reason other than the SOPS hook" >&2
  cat "$SECRETS_TEST_DIR/plaintext-dir-hook.log" >&2
  exit 1
fi
sops encrypt -i secrets/app.yaml
if grep -Fq 'harmless-dir-value' secrets/app.yaml; then
  echo "FAIL: encrypted secrets/app.yaml still contains the test plaintext" >&2
  exit 1
fi
git add secrets/app.yaml
git commit -q -m 'test: commit encrypted secrets/ file'
sops exec-env secrets/app.yaml 'test "$APP_DIR_TOKEN" = "harmless-dir-value"'

# The secret is present for the child process and does not escape into this shell.
sops exec-env secrets.yaml 'test "$APP_TEST_TOKEN" = "harmless-test-value"'
SOPS_AGE_KEY_FILE="$SECRETS_TEST_DIR/backup-key.txt" \
  sops exec-env secrets.yaml 'test "$APP_TEST_TOKEN" = "harmless-test-value"'
if [[ -n "${APP_TEST_TOKEN+x}" ]]; then
  echo "FAIL: SOPS secret leaked into the parent shell environment" >&2
  exit 1
fi
echo "PASS secrets encryption hook and command-scoped injection"
TEST
