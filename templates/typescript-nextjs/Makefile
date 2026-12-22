# Thin, discoverable front for the dev shell and Docker. Run `make` (or `make help`) to list the targets.
# Works with or without direnv: outside the devenv shell, each command is run through `devenv shell --` when devenv is installed.

# Inside a devenv shell (or without devenv installed), commands run directly, using the tools on your PATH.
RUN := $(if $(DEVENV_ROOT),,$(if $(shell command -v devenv 2>/dev/null),devenv shell --))

.DEFAULT_GOAL := help
.PHONY: help bootstrap setup install dev db psql build start test test-db migrate lint fmt typecheck ci clean up down logs smoke

help: ## List the targets
	@awk 'BEGIN {FS = ":.*## "} /^[a-zA-Z0-9_-]+:.*## / {printf "  \033[1m%-12s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)

bootstrap: ## Once: scaffold with create-next-app and add this template's layers
	$(RUN) node scripts/bootstrap.mjs

setup: ## Create .env with a random Postgres password, if it does not exist
	$(RUN) pnpm run setup

.env:
	$(MAKE) setup

install: ## Install dependencies with pnpm
	$(RUN) pnpm install

dev: .env ## Start Postgres in Docker, apply migrations, run the dev server on :3000
	$(RUN) pnpm run dev:full

db: .env ## Start just Postgres in Docker
	$(RUN) pnpm run db:up

psql: ## Open a psql shell in the database container
	docker compose exec db psql -U postgres app

build: ## Production build
	$(RUN) pnpm run build

start: ## Serve the production build
	$(RUN) pnpm run start

test: ## Run the unit tests (node --test)
	$(RUN) pnpm run test

test-db: .env ## Integration tests against Postgres in Docker (starts the database if needed)
	$(RUN) sh -c 'pnpm run db:up && pnpm run migrate && pnpm run test:db'

migrate: .env ## Apply the SQL migrations in migrations/ (needs Postgres: make up)
	$(RUN) pnpm run migrate

lint: ## Lint and check formatting (biome)
	$(RUN) pnpm run lint

fmt: ## Fix lint issues, sort imports, format (biome)
	$(RUN) pnpm run fmt

typecheck: ## Type-check without emitting
	$(RUN) pnpm run typecheck

ci: ## What CI runs: install, lint, typecheck, test, build
	$(RUN) sh -c 'pnpm install && pnpm run lint && pnpm run typecheck && pnpm run test && pnpm run build'

clean: ## Remove build output
	rm -rf .next out dist

up: .env ## Start the whole stack in Docker: migrations, then the app on :3000 and Postgres on :5432
	docker compose up --build -d --wait

down: ## Stop the stack and delete its database volume
	docker compose down -v

logs: ## Follow the stack's logs
	docker compose logs -f

smoke: ## Check a running stack: the API stores and returns a note
	sh scripts/smoke.sh
