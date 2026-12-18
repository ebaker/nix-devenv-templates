# Thin, discoverable front for the dev shell. Run `make` (or `make help`) to list the targets.
# Works with or without direnv: outside the devenv shell, each command is run through `devenv shell --` when devenv is installed.

# Inside a devenv shell (or without devenv installed), commands run directly, using the tools on your PATH.
RUN := $(if $(DEVENV_ROOT),,$(if $(shell command -v devenv 2>/dev/null),devenv shell --))
ARGS ?=

.DEFAULT_GOAL := help
.PHONY: help build test lint fmt run ci clean

help: ## List the targets
	@awk 'BEGIN {FS = ":.*## "} /^[a-zA-Z0-9_-]+:.*## / {printf "  \033[1m%-12s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)

build: ## cargo build
	$(RUN) cargo build

test: ## cargo test
	$(RUN) cargo test

lint: ## clippy, warnings as errors
	$(RUN) cargo lint

fmt: ## cargo fmt
	$(RUN) cargo fmt

run: ## cargo run (ARGS="-- args")
	$(RUN) cargo run $(ARGS)

ci: ## What CI runs: format check, lint, test, build
	$(RUN) sh -c 'cargo fmt --check && cargo lint && cargo test && cargo build'

clean: ## cargo clean
	$(RUN) cargo clean
