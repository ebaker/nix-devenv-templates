# Thin, discoverable front for project commands. Run `make` (or `make help`) to list targets.
# Outside devenv, targets use `devenv shell --` when devenv is installed.
# Inside devenv (or without it), targets use tools directly from PATH.
RUN := $(if $(DEVENV_ROOT),,$(if $(shell command -v devenv 2>/dev/null),devenv shell --))
ARGS ?=

.DEFAULT_GOAL := help
.PHONY: help build test lint format format-check run ci clean commit-check

help: ## List the targets
	@awk 'BEGIN {FS = ":.*## "} /^[a-zA-Z0-9_-]+:.*## / {printf "  \033[1m%-12s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)

build: ## cargo build
	$(RUN) cargo build

test: ## cargo test
	$(RUN) cargo test

lint: ## clippy, warnings as errors
	$(RUN) cargo lint

format: ## cargo fmt
	$(RUN) cargo fmt

format-check: ## Check Rust formatting
	$(RUN) cargo fmt --check

run: ## cargo run (ARGS="-- args")
	$(RUN) cargo run $(ARGS)

ci: ## What CI runs: format check, lint, test, build
	$(RUN) $(MAKE) --no-print-directory -j1 format-check lint test build

RANGE ?= origin/main..HEAD
commit-check: ## Check commit messages are Conventional Commits (RANGE=<rev-range>, default origin/main..HEAD)
	$(RUN) convco check $(RANGE)

clean: ## cargo clean
	$(RUN) cargo clean
