# Thin, discoverable front for project commands. Run `make` (or `make help`) to list targets.
# Outside devenv, targets use `devenv shell --` when devenv is installed.
# Inside devenv (or without it), targets use tools directly from PATH.
RUN := $(if $(DEVENV_ROOT),,$(if $(shell command -v devenv 2>/dev/null),devenv shell --))

.DEFAULT_GOAL := help
.PHONY: help format hooks ci clean commit-check

help: ## List the targets
	@awk 'BEGIN {FS = ":.*## "} /^[a-zA-Z0-9_-]+:.*## / {printf "  \033[1m%-12s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)

format: ## Format the code with your language's formatter (add it; see README)
	@echo "No formatter yet: add your language's format command to the format target (see README)"

hooks: ## Run the devenv git hooks on every file (needs devenv)
	$(RUN) pre-commit run --all-files

ci: ## What CI runs: your project's checks (add them; they must work without devenv)
	@echo "No checks yet: add your language's lint and test commands to the ci target (see README)"

RANGE ?= origin/main..HEAD
commit-check: ## Check commit messages are Conventional Commits (RANGE=<rev-range>, default origin/main..HEAD)
	$(RUN) convco check $(RANGE)

clean: ## Remove build output (nothing yet; add yours)
	@echo "nothing to clean"
