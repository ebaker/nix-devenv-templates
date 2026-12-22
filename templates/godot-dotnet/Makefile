# Thin, discoverable front for the dev shell. Run `make` (or `make help`) to list the targets.
# Works with or without direnv: outside the devenv shell, each command is run through `devenv shell --` when devenv is installed.

# Inside a devenv shell (or without devenv installed), commands run directly, using the tools on your PATH.
RUN := $(if $(DEVENV_ROOT),,$(if $(shell command -v devenv 2>/dev/null),devenv shell --))
PRESET ?= Windows Desktop
OUT    ?= build/game.exe

.DEFAULT_GOAL := help
.PHONY: help build test test-runtime lint fmt import export editor ci clean

DOTNET := sh scripts/dotnet.sh

help: ## List the targets
	@awk 'BEGIN {FS = ":.*## "} /^[a-zA-Z0-9_-]+:.*## / {printf "  \033[1m%-12s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)

build: ## dotnet build, warnings as errors
	$(RUN) $(DOTNET) build -warnaserror

test: ## Run xUnit tests and the headless Godot runtime smoke test
	$(RUN) $(DOTNET) test --project Game.xunit
	$(RUN) $(MAKE) test-runtime

test-runtime: ## Start the configured main scene in headless Godot and check it enters the scene tree
	$(RUN) $(DOTNET) build Game.csproj -warnaserror
	$(RUN) sh scripts/godot-runtime-test.sh

lint: ## Check project C# formatting (dotnet format)
	$(RUN) $(DOTNET) format Game.slnx --verify-no-changes --include Main.cs Game.xunit/MainSceneTests.cs

fmt: ## Format project C# (dotnet format)
	$(RUN) $(DOTNET) format Game.slnx --include Main.cs Game.xunit/MainSceneTests.cs

import: ## Import assets into .godot/ (fresh checkout)
	$(RUN) sh scripts/godot-import.sh

export: ## Export a preset (PRESET="Windows Desktop" OUT=build/game.exe)
	$(RUN) sh scripts/godot-export.sh "$(PRESET)" "$(OUT)"

editor: ## Open the Godot editor
	$(RUN) sh scripts/godot.sh --editor --path .

ci: ## What CI runs: format check, build, asset import, unit and runtime tests
	$(RUN) sh -c 'sh scripts/dotnet.sh format Game.slnx --verify-no-changes --include Main.cs Game.xunit/MainSceneTests.cs && sh scripts/dotnet.sh build -warnaserror && sh scripts/godot-import.sh && sh scripts/dotnet.sh test --project Game.xunit && sh scripts/dotnet.sh build Game.csproj -warnaserror && sh scripts/godot-runtime-test.sh'

clean: ## Remove build output
	rm -rf build bin obj Game.xunit/bin Game.xunit/obj .godot .mono TestResults
