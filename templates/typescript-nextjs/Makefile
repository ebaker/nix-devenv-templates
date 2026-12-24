# Thin, discoverable front for project commands. Run `make` (or `make help`) to list targets.
# Outside devenv, targets use `devenv shell --` when devenv is installed.
# Inside devenv (or without it), targets use tools directly from PATH.
RUN := $(if $(DEVENV_ROOT),,$(if $(shell command -v devenv 2>/dev/null),devenv shell --))
ARGS ?=

.DEFAULT_GOAL := help
.PHONY: help bootstrap setup install dev db psql build start test test-db migrate lint format typecheck ci clean up down reset logs smoke commit-check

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

test: ## Run unit tests (ARGS="path/to/test")
	$(RUN) pnpm run test $(ARGS)

test-db: .env ## Integration tests against Postgres in Docker (starts the database if needed)
	$(RUN) sh -c 'pnpm run db:up && pnpm run migrate && pnpm run test:db'

migrate: .env ## Apply the SQL migrations in migrations/ (needs Postgres: make db)
	$(RUN) pnpm run migrate

lint: ## Lint and check formatting (biome)
	$(RUN) pnpm run lint

format: ## Fix lint issues, sort imports, format (biome)
	$(RUN) pnpm run format

typecheck: ## Type-check without emitting
	$(RUN) pnpm run typecheck

ci: ## What CI runs: install, lint, typecheck, test, build
	$(RUN) $(MAKE) --no-print-directory -j1 install lint typecheck test build

RANGE ?= origin/main..HEAD
commit-check: ## Check commit messages are Conventional Commits (RANGE=<rev-range>, default origin/main..HEAD)
	$(RUN) convco check $(RANGE)

clean: ## Remove build output
	rm -rf .next out dist

up: .env ## Start the whole stack in Docker: migrations, then the app on :3000 and Postgres on :5432
	docker compose up --build -d --wait

down: ## Stop the stack and keep its database volume
	docker compose down

reset: ## Stop the stack and DELETE its database volume
	docker compose down -v

logs: ## Follow the stack's logs
	docker compose logs -f

smoke: ## Check a running stack: the API stores and returns a note
	sh scripts/smoke.sh
