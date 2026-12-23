{ pkgs, ... }:

let
  # Rejects obvious plaintext secret files before commit. This is a guardrail,
  # not a substitute for reviewing staged files.
  checkEncrypted = pkgs.writeShellScript "check-sops-encrypted" ''
    status=0
    for f in "$@"; do
      if ! ${pkgs.gnugrep}/bin/grep -q 'ENC\[AES256_GCM,' "$f"; then
        echo "$f is not SOPS-encrypted. Encrypt it with: sops encrypt -i $f" >&2
        status=1
      fi
    done
    exit $status
  '';
in
{
  # Tools only. Nothing here decrypts or exports secret values into the shell:
  # secrets are injected per command with `sops exec-env` (see SECRETS-SOPS.md).
  packages = [
    pkgs.sops
    pkgs.age
  ];

  git-hooks.hooks.sops-encrypted = {
    enable = true;
    name = "secrets files are sops-encrypted";
    entry = "${checkEncrypted}";
    # secrets.yaml, secrets.prod.json, secrets/db.env ... but not the plaintext example.
    # Keep in step with path_regex in .sops.yaml, so every file the hook checks can be encrypted.
    files = "(^|/)secrets([._-][^/]*)?\\.(ya?ml|json|env|ini)$|(^|/)secrets/[^/]+$";
    excludes = [ "(^|/)secrets\\.example\\.(ya?ml|json|env)$" ];
  };
}
