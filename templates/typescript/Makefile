# Thin, discoverable front for the dev shell. Run `make` (or `make help`) to list the targets.
# Works with or without direnv: outside the devenv shell, each command is run through `devenv shell --` when devenv is installed.

# Inside a devenv shell (or without devenv installed), commands run directly, using the tools on your PATH.
RUN := $(if $(DEVENV_ROOT),,$(if $(shell command -v devenv 2>/dev/null),devenv shell --))

.DEFAULT_GOAL := help
.PHONY: help install test lint fmt typecheck build ci clean

help: ## List the targets
	@awk 'BEGIN {FS = ":.*## "} /^[a-zA-Z0-9_-]+:.*## / {printf "  \033[1m%-12s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)

install: ## Install dependencies with pnpm
	$(RUN) pnpm install

test: ## Run the tests (node --test)
	$(RUN) pnpm run test

lint: ## Lint and check formatting (biome)
	$(RUN) pnpm run lint

fmt: ## Fix lint issues, sort imports, format (biome)
	$(RUN) pnpm run fmt

typecheck: ## Type-check without emitting
	$(RUN) pnpm run typecheck

build: ## Compile to dist/
	$(RUN) pnpm run build

ci: ## What CI runs: install, lint, typecheck, test, build
	$(RUN) sh -c 'pnpm install && pnpm run lint && pnpm run typecheck && pnpm run test && pnpm run build'

clean: ## Remove build output
	rm -rf dist
