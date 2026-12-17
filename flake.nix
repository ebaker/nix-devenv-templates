{
  description = "devenv project templates";

  outputs = { self }: {
    templates = {
      python = {
        path = ./templates/python;
        description = "Python 3 + venv + pip/uv + ruff";
      };
      godot-dotnet = {
        path = ./templates/godot-dotnet;
        description = "Godot 4 (Mono) with .NET 8 SDK";
      };
      typescript = {
        path = ./templates/typescript;
        description = "Node 22 + pnpm + TypeScript";
      };
      agents = {
        path = ./templates/agents;
        description = "Add-on: AGENTS.md, Claude Code + opencode + Codex config, .env.example";
      };
      rust = {
        path = ./templates/rust;
        description = "Rust stable toolchain via devenv";
      };
    };
  };
}
