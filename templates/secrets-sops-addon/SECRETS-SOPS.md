# Application secrets with SOPS and age

This add-on lets an existing project keep SOPS-encrypted app configuration in Git and provide decrypted values to one child command with `sops exec-env`. It does not decrypt secrets when the devenv shell starts, and it does not configure NixOS runtime secrets.

Added from the [`secrets-sops-addon` add-on](https://github.com/ebaker/nix-devenv-templates/tree/main/templates/secrets-sops-addon) in nix-devenv-templates.

## Add it to a project

From the root of an initialized project that already uses devenv:

```sh
nix flake init -t github:ebaker/nix-devenv-templates#secrets-sops-addon
```

The add-on writes `.sops.yaml`, `devenv.secrets-sops.nix`, `secrets.example.yaml`, `secrets-sops.gitignore`, and this document. It does not replace the project's `devenv.nix`, `.gitignore`, or README. If the project already has `.sops.yaml` or one of these add-on files, merge the relevant contents manually before initializing; `nix flake init` will refuse to overwrite a file with different contents.

Import the helper from the existing `devenv.nix`:

```nix
{ pkgs, ... }:
{
  imports = [ ./devenv.secrets-sops.nix ];

  # Keep the project's existing settings here.
}
```

If the file already has an `imports` list, add `./devenv.secrets-sops.nix` to it. Merge the ignore entries from `secrets-sops.gitignore` into the existing `.gitignore`, then remove the snippet file. Commit the add-on files with the project.

Tell coding agents about the add-on: the host project's `AGENTS.md` does not mention it. Add a line such as: "Secrets: see `SECRETS-SOPS.md`. `secrets.yaml` is SOPS-encrypted; never decrypt it to a file or print its values, and pass secrets to one command with `sops exec-env`."

## Create and encrypt secrets

Create an age identity for each authorized machine. Keep each private identity outside the repository; only its public recipient belongs in `.sops.yaml`. SOPS uses different default identity directories on Linux/WSL and macOS, so either use the platform path below or set `SOPS_AGE_KEY_FILE` explicitly.

Linux and WSL:

```sh
umask 077
mkdir -p "$HOME/.config/sops/age"
age-keygen -o "$HOME/.config/sops/age/keys.txt"
age-keygen -y "$HOME/.config/sops/age/keys.txt"
```

macOS:

```sh
umask 077
mkdir -p "$HOME/Library/Application Support/sops/age"
age-keygen -o "$HOME/Library/Application Support/sops/age/keys.txt"
age-keygen -y "$HOME/Library/Application Support/sops/age/keys.txt"
```

Replace both recipient placeholders in `.sops.yaml`. Use a separate offline backup identity and keep its private key offline. If you choose another key location, set `SOPS_AGE_KEY_FILE` to that identity file for the commands that use SOPS.

Create the encrypted project file:

```sh
cp secrets.example.yaml secrets.yaml
$EDITOR secrets.yaml
sops encrypt -i secrets.yaml
git add secrets.yaml
```

The hook and the `.sops.yaml` rule cover the same files: `secrets.yaml` and variants such as `secrets.prod.json`, `secrets-staging.env` or `secrets_ci.ini` (extensions `yaml`, `yml`, `json`, `env`, `ini`), and every file directly inside a `secrets/` directory. Keep only fake values in `secrets.example.yaml`, which the hook skips. `sops edit secrets.yaml` edits the encrypted file later. The configured Git hook rejects staged files matching the secret-file patterns if they lack SOPS-encrypted values. Treat the hook as a mistake detector, not as a complete security boundary.

## Run an application

Pass secrets to a child process only:

```sh
sops exec-env secrets.yaml 'make run'
```

SOPS puts the values in the child command's environment. Avoid printing them or exporting them into a long-lived shell. This is convenient for local tools, but environment variables can be inspected by the container engine and may be visible to processes in the container. For Compose deployments, prefer file-based Compose secrets when the service supports reading credentials from files. Never put secret values in Dockerfile `ARG` or `ENV` instructions.

## Without devenv

Collaborators without Nix install `sops` and `age` from the system package manager (for example `brew install sops age`, or the distribution's packages). Encrypting, `sops edit` and `sops exec-env` work the same. The `sops-encrypted` commit hook comes from devenv `git-hooks`, so it does not run for them: the mistake detector is absent, and a plaintext secret file can be committed. Check `git diff --cached` before committing files that match the secret-file patterns.

## Key and recovery practices

- Keep private age identities out of Git, the Nix store, and project directories. Restrict identity file permissions and maintain a tested offline backup.
- Add a recipient for each machine that needs access. To remove a compromised recipient, update the encrypted file's keys and rotate the actual credentials; old Git revisions remain decryptable by old identities.
- Anyone holding an authorized identity can decrypt every value encrypted to that recipient. Split files and recipients when projects need separate access boundaries.
- SOPS leaves keys and file structure visible; values and comments are encrypted.

This add-on supplies `sops` and `age` only. Hardware-backed identities, keychain integration, CI key delivery, and `sops-nix` deployment are outside its scope and are not tested here.
