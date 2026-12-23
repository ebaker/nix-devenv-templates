# Thin, discoverable front for project commands. Run `make` (or `make help`) to list targets.
# Outside devenv, targets use `devenv shell --` when devenv is installed.
# Inside devenv (or without it), targets use tools directly from PATH.
RUN := $(if $(DEVENV_ROOT),,$(if $(shell command -v devenv 2>/dev/null),devenv shell --))
ARGS ?=

.DEFAULT_GOAL := help
.PHONY: help lock lock-check test lint format typecheck ci clean commit-check

help: ## List the targets
	@awk 'BEGIN {FS = ":.*## "} /^[a-zA-Z0-9_-]+:.*## / {printf "  \033[1m%-12s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)

lock: ## Update uv.lock after editing dependencies in pyproject.toml
	$(RUN) uv lock

lock-check: ## Fail if uv.lock does not match pyproject.toml
	$(RUN) uv lock --check

test: ## Run pytest (ARGS="-k name")
	$(RUN) pytest $(ARGS)

lint: ## Lint and check formatting (ruff)
	$(RUN) sh -c 'ruff check . && ruff format --check .'

format: ## Fix lint issues, sort imports, format (ruff)
	$(RUN) sh -c 'ruff check --fix . && ruff format .'

typecheck: ## Type-check with ty
	$(RUN) ty check

ci: ## What CI runs: lock-check, lint, typecheck, test
	$(RUN) $(MAKE) --no-print-directory -j1 lock-check lint typecheck test

RANGE ?= origin/main..HEAD
commit-check: ## Check commit messages are Conventional Commits (RANGE=<rev-range>, default origin/main..HEAD)
	$(RUN) convco check $(RANGE)

clean: ## Remove caches
	rm -rf .pytest_cache .ruff_cache __pycache__
