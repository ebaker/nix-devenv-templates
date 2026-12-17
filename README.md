# nix-devenv-templates

[devenv](https://devenv.sh) project templates, usable with `nix flake init`.

| Template | Contents |
|---|---|
| `python` | Python 3.12, venv, pip + uv, ruff, pytest |
| `godot-dotnet` | .NET 10 SDK, Godot 4.7 Mono, export templates, headless import/export scripts (Linux, Apple Silicon) |
| `typescript` | Node 22, pnpm, TypeScript |
| `agents` | Add-on for any project: `AGENTS.md`, Claude Code / opencode / Codex config, `.env.example` |
| `rust` | Rust stable, clippy, rustfmt, rust-analyzer |

## Use

```sh
nix flake init -t github:<you>/nix-devenv-templates#python
direnv allow   # or: devenv shell
```

Requires [Nix](https://nixos.org), [devenv](https://devenv.sh/getting-started/) and optionally direnv.
Local path works too: `nix flake init -t ~/r/nix-devenv-templates#python`.

## AI agent layer

`agents` is an add-on, not a standalone project. Run it in a project that already has a devenv template:

```sh
nix flake init -t github:ebaker/nix-devenv-templates#agents
```

- `AGENTS.md` holds the project instructions once. `CLAUDE.md` is just `@AGENTS.md`; opencode and Codex read `AGENTS.md` directly.
- `.claude/settings.json` denies reading `.env`. `opencode.json` limits opencode to OpenAI, OpenRouter and Anthropic.
- `.env.example` lists the API key names. Copy it to `.env` (gitignored); devenv loads it, so keys never enter the repo.
- `devenv.agents.nix` adds `opencode` and `codex` to the shell, and loads `.env`. Add `imports = [ ./devenv.agents.nix ];` to your `devenv.nix`.
- OpenRouter routes to third-party providers: set its data policy (deny training, no retention) in your account before sending private code.

## Godot notes

- Commands: `godot`, `godot-import`, `godot-export "<preset>" <out>`, and on Linux `godot-xvfb`. Windows, Linux and macOS exports all work from either OS, using the export templates from nixpkgs.
- The project needs `export_presets.cfg` (create presets once, in the editor or by hand), a `.sln` next to the `.csproj` for exports, and `<TargetFramework>net10.0</TargetFramework>`.
- nixpkgs' Godot wrapper puts a .NET 8 SDK first on `PATH`, so the template runs the unwrapped editor (`$GODOT_BIN`) with the .NET 10 SDK.
- macOS exports need `rendering/textures/vram_compression/import_etc2_astc=true` in `project.godot` (arm64/universal), and ad-hoc signing (`codesign/codesign=1`) so the app runs on Apple Silicon.
- Under WSL it forces software rendering, because the GPU pass-through can crash Godot.
- On Apple Silicon the first `devenv shell` may compile Godot if it is not in the binary cache.

## Add a template

Create `templates/<name>/` with `devenv.nix`, `devenv.yaml`, `.envrc`, `.gitignore`, then register it in `flake.nix`.
