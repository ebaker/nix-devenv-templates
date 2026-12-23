# Thin, discoverable front for project commands. Run `make` (or `make help`) to list targets.
# Outside devenv, targets use `devenv shell --` when devenv is installed.
# Inside devenv (or without it), targets use tools directly from PATH.
RUN := $(if $(DEVENV_ROOT),,$(if $(shell command -v devenv 2>/dev/null),devenv shell --))
PRESET ?= Windows Desktop
OUT    ?= build/Game.exe

.DEFAULT_GOAL := help
.PHONY: help build test test-runtime lint format godot-import godot-export godot-editor ci clean commit-check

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

format: ## Format project C# (dotnet format)
	$(RUN) $(DOTNET) format Game.slnx --include Main.cs Game.xunit/MainSceneTests.cs

godot-import: ## Import assets into .godot/ (fresh checkout)
	$(RUN) sh scripts/godot-import.sh

godot-export: ## Export a preset (PRESET="Windows Desktop" OUT=build/Game.exe)
	$(RUN) sh scripts/godot-export.sh "$(PRESET)" "$(OUT)"

godot-editor: ## Open the Godot editor
	$(RUN) sh scripts/godot.sh --editor --path .

ci: ## What CI runs: format check, build, asset import, unit and runtime tests
	$(RUN) $(MAKE) --no-print-directory -j1 lint build godot-import test

RANGE ?= origin/main..HEAD
commit-check: ## Check commit messages are Conventional Commits (RANGE=<rev-range>, default origin/main..HEAD)
	$(RUN) convco check $(RANGE)

clean: ## Remove build output
	rm -rf build bin obj Game.xunit/bin Game.xunit/obj .godot .mono TestResults
