# Thin, discoverable front for the dev shell. Run `make` (or `make help`) to list the targets.
# Works with or without direnv: outside the devenv shell, each command is run through `devenv shell --`.

RUN := $(if $(DEVENV_ROOT),,devenv shell --)
SLN    ?= Game.sln
PRESET ?= Windows Desktop
OUT    ?= build/game.exe

.DEFAULT_GOAL := help
.PHONY: help build lint fmt import export editor ci clean

help: ## List the targets
	@awk 'BEGIN {FS = ":.*## "} /^[a-zA-Z0-9_-]+:.*## / {printf "  \033[1m%-12s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)

build: ## dotnet build, warnings as errors
	$(RUN) dotnet build -warnaserror

lint: ## Check C# formatting (dotnet format)
	$(RUN) dotnet format $(SLN) --verify-no-changes

fmt: ## Format C# (dotnet format)
	$(RUN) dotnet format $(SLN)

import: ## Import assets into .godot/ (fresh checkout)
	$(RUN) godot-import

export: ## Export a preset (PRESET="Windows Desktop" OUT=build/game.exe)
	$(RUN) godot-export "$(PRESET)" "$(OUT)"

editor: ## Open the Godot editor
	$(RUN) godot --editor --path .

ci: ## What CI runs: format check, build, asset import
	$(RUN) sh -c 'dotnet format $(SLN) --verify-no-changes && dotnet build -warnaserror && godot-import'

clean: ## Remove build output
	rm -rf build bin obj
