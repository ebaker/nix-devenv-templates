# Thin, discoverable front for project commands. Run `make` (or `make help`) to list targets.
# Outside devenv, targets use `devenv shell --` when devenv is installed.
# Inside devenv (or without it), targets use tools directly from PATH.
RUN := $(if $(DEVENV_ROOT),,$(if $(shell command -v devenv 2>/dev/null),devenv shell --))
DEVENV ?= devenv
SYSTEM ?= $(shell nix eval --impure --raw --expr builtins.currentSystem)
.DEFAULT_GOAL := help
.PHONY: help init format lint check-locks check build test test-vm ci clean commit-check
help: ## List the targets
	@awk 'BEGIN {FS = ":.*## "} /^[a-zA-Z0-9_-]+:.*## / {printf "  \033[1m%-12s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)
format: check-locks ## Format Nix files
	$(RUN) nix fmt
lint: check-locks ## Run Nix format and static checks
	$(RUN) sh -c 'nix fmt -- --ci && statix check . && deadnix --fail .'
init: ## Create flake.lock and devenv.lock; commit both lockfiles
	nix flake lock
	$(DEVENV) update
check-locks: ## Require both generated-project lockfiles
	@test -s flake.lock || { echo "run make init and commit flake.lock" >&2; exit 1; }
	@test -s devenv.lock || { echo "run make init and commit devenv.lock" >&2; exit 1; }
check: check-locks ## Evaluate flake outputs and module checks
	$(RUN) nix flake check --no-update-lock-file --no-build --all-systems
build: check-locks ## Build the example package
	$(RUN) nix build --no-update-lock-file .#hello
	$(RUN) nix build --no-update-lock-file

test: check-locks ## Build and run package and fast module checks
	$(RUN) nix build --no-update-lock-file .#checks.$(SYSTEM).package-runs .#checks.$(SYSTEM).home-manager-module-mock-evaluate
	$(if $(filter %-linux,$(SYSTEM)),$(RUN) nix build --no-update-lock-file .#checks.$(SYSTEM).nixos-module-evaluate,)
	$(RUN) nix run --no-update-lock-file .#hello
	$(RUN) nix run --no-update-lock-file

test-vm: ## Build and run the optional NixOS VM integration test (Linux only)
	$(RUN) nix build --no-update-lock-file .#checks.x86_64-linux.vm-integration
ci: ## Fast CI validation, no VM test
	$(RUN) $(MAKE) --no-print-directory -j1 lint check test
RANGE ?= origin/main..HEAD
commit-check: ## Check commit messages are Conventional Commits (RANGE=<rev-range>, default origin/main..HEAD)
	$(RUN) convco check $(RANGE)

clean: ## Remove local flake build links
	rm -f result result-*
