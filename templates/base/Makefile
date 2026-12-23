# Thin, discoverable front for project commands. Run `make` (or `make help`) to list targets.
# Outside devenv, targets use `devenv shell --` when devenv is installed.
# Inside devenv (or without it), targets use tools directly from PATH.
RUN := $(if $(DEVENV_ROOT),,$(if $(shell command -v devenv 2>/dev/null),devenv shell --))

.DEFAULT_GOAL := help
.PHONY: help format ci clean

help: ## List the targets
	@awk 'BEGIN {FS = ":.*## "} /^[a-zA-Z0-9_-]+:.*## / {printf "  \033[1m%-12s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)

format: ## Run the git hooks on every file (fixes what they can)
	$(RUN) pre-commit run --all-files

ci: ## What CI runs: the same hooks, failing if anything needs fixing
	$(RUN) pre-commit run --all-files

clean: ## Remove build output (nothing yet; add yours)
	@echo "nothing to clean"
