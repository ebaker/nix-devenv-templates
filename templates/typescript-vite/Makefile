# Thin, discoverable front for the dev server and build. Run `make` to list targets.
# Outside devenv, commands are wrapped in `devenv shell --` when devenv is installed.

RUN := $(if $(DEVENV_ROOT),,$(if $(shell command -v devenv 2>/dev/null),devenv shell --))

.DEFAULT_GOAL := help
.PHONY: help bootstrap install dev build preview test lint fmt typecheck ci clean

help: ## List the targets
	@awk 'BEGIN {FS = ":.*## "} /^[a-zA-Z0-9_-]+:.*## / {printf "  \033[1m%-12s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)

bootstrap: ## Once: scaffold with create-vite and add this template's layers
	$(RUN) node scripts/bootstrap.mjs

install: ## Install dependencies with pnpm
	$(RUN) pnpm install

dev: ## Start Vite on :5173
	$(RUN) pnpm run dev --host 0.0.0.0

build: ## Type-check and build to dist/
	$(RUN) pnpm run build

preview: ## Serve the production build locally
	$(RUN) pnpm run preview

test: ## Run the component tests (Vitest + jsdom)
	$(RUN) pnpm run test

lint: ## Lint and check formatting (biome)
	$(RUN) pnpm run lint

fmt: ## Fix lint issues, sort imports, format (biome)
	$(RUN) pnpm run fmt

typecheck: ## Type-check without emitting
	$(RUN) pnpm run typecheck

ci: ## What CI runs: install, lint, typecheck, test, build
	$(RUN) sh -c 'pnpm install && pnpm run lint && pnpm run typecheck && pnpm run test && pnpm run build'

clean: ## Remove generated output
	rm -rf dist *.tsbuildinfo
