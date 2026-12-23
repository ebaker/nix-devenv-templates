# Thin, discoverable front for project commands. Run `make` (or `make help`) to list targets.
# Outside devenv, targets use `devenv shell --` when devenv is installed (unless DEVENV=0).
# Inside devenv (or without it), targets use tools directly from PATH.
# Ordinary Compose commands work without Nix when Docker Compose is installed.
DEVENV ?= 1
RUN := $(if $(DEVENV_ROOT),,$(if $(filter 0,$(DEVENV)),,$(if $(shell command -v devenv 2>/dev/null),devenv shell --)))
.DEFAULT_GOAL := help
.PHONY: help up down restart logs status pull check test test-runtime ci clean commit-check
help: ## List the targets
	@awk 'BEGIN {FS = ":.*## "} /^[a-zA-Z0-9_-]+:.*## / {printf "  \033[1m%-12s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)
up: ## Start service in background
	$(RUN) docker compose up -d
down: ## Stop services and preserve named volumes
	$(RUN) docker compose down
restart: ## Restart service
	$(RUN) docker compose restart
logs: ## Follow service logs
	$(RUN) docker compose logs -f
status: ## Show service status
	$(RUN) docker compose ps
pull: ## Pull pinned images
	$(RUN) docker compose pull
check: ## Validate Compose configuration and environment handling without starting containers
	$(RUN) bash scripts/check.sh
test: test-runtime ## Run isolated runtime smoke test when a Docker daemon is available
test-runtime: ## Run isolated runtime smoke test when a Docker daemon is available
	$(RUN) bash scripts/test-runtime.sh
ci: check ## Static CI validation; does not require a running daemon
RANGE ?= origin/main..HEAD
commit-check: ## Check commit messages are Conventional Commits (RANGE=<rev-range>, default origin/main..HEAD)
	$(RUN) convco check $(RANGE)

clean: ## Stop services and preserve persistent volumes
	$(RUN) sh -c 'if docker info >/dev/null 2>&1; then docker compose down; else echo "Docker daemon unavailable; nothing to clean"; fi'
