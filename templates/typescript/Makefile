# Thin, discoverable front for project commands. Run `make` (or `make help`) to list targets.
# Outside devenv, targets use `devenv shell --` when devenv is installed.
# Inside devenv (or without it), targets use tools directly from PATH.
RUN := $(if $(DEVENV_ROOT),,$(if $(shell command -v devenv 2>/dev/null),devenv shell --))
ARGS ?=

.DEFAULT_GOAL := help
.PHONY: help install test lint format typecheck build ci clean commit-check

help: ## List the targets
	@awk 'BEGIN {FS = ":.*## "} /^[a-zA-Z0-9_-]+:.*## / {printf "  \033[1m%-12s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)

install: ## Install dependencies with pnpm
	$(RUN) pnpm install

test: ## Run the tests (ARGS="path/to/test")
	$(RUN) pnpm run test $(ARGS)

lint: ## Lint and check formatting (biome)
	$(RUN) pnpm run lint

format: ## Fix lint issues, sort imports, format (biome)
	$(RUN) pnpm run format

typecheck: ## Type-check without emitting
	$(RUN) pnpm run typecheck

build: ## Compile to dist/
	$(RUN) pnpm run build

ci: ## What CI runs: install, lint, typecheck, test, build
	$(RUN) $(MAKE) --no-print-directory -j1 install lint typecheck test build

RANGE ?= origin/main..HEAD
commit-check: ## Check commit messages are Conventional Commits (RANGE=<rev-range>, default origin/main..HEAD)
	$(RUN) convco check $(RANGE)

clean: ## Remove build output
	rm -rf dist
