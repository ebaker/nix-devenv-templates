# Thin, discoverable front for the dev shell. Run `make` (or `make help`) to list the targets.
# Works with or without direnv: outside the devenv shell, each command is run through `devenv shell --` when devenv is installed.

# Inside a devenv shell (or without devenv installed), commands run directly, using the tools on your PATH.
RUN := $(if $(DEVENV_ROOT),,$(if $(shell command -v devenv 2>/dev/null),devenv shell --))
ARGS ?=

.DEFAULT_GOAL := help
.PHONY: help test lint fmt typecheck ci clean

help: ## List the targets
	@awk 'BEGIN {FS = ":.*## "} /^[a-zA-Z0-9_-]+:.*## / {printf "  \033[1m%-12s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)

test: ## Run pytest (ARGS="-k name")
	$(RUN) pytest $(ARGS)

lint: ## Lint and check formatting (ruff)
	$(RUN) sh -c 'ruff check . && ruff format --check .'

fmt: ## Fix lint issues, sort imports, format (ruff)
	$(RUN) sh -c 'ruff check --fix . && ruff format .'

typecheck: ## Type-check with ty
	$(RUN) ty check

ci: ## What CI runs: lint, typecheck, test
	$(RUN) sh -c 'ruff check . && ruff format --check . && ty check && pytest'

clean: ## Remove caches
	rm -rf .pytest_cache .ruff_cache __pycache__
