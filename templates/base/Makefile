# Thin, discoverable front for the dev shell. Run `make` (or `make help`) to list the targets.
# Works with or without direnv: outside the devenv shell, each command is run through `devenv shell --` when devenv is installed.

# Inside a devenv shell (or without devenv installed), commands run directly, using the tools on your PATH.
RUN := $(if $(DEVENV_ROOT),,$(if $(shell command -v devenv 2>/dev/null),devenv shell --))

.DEFAULT_GOAL := help
.PHONY: help fmt ci clean

help: ## List the targets
	@awk 'BEGIN {FS = ":.*## "} /^[a-zA-Z0-9_-]+:.*## / {printf "  \033[1m%-12s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)

fmt: ## Run the git hooks on every file (fixes what they can)
	$(RUN) pre-commit run --all-files

ci: ## What CI runs: the same hooks, failing if anything needs fixing
	$(RUN) pre-commit run --all-files

clean: ## Remove build output (nothing yet; add yours)
	@echo "nothing to clean"
