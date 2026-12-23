# Maintenance targets for this repo. Run `make` to list them.
# Needs devenv (https://devenv.sh); without it, set DEVENV="nix run nixpkgs#devenv --".

DEVENV    ?= devenv
TEMPLATES := base nix compose python typescript typescript-vite typescript-nextjs rust godot-dotnet
ADDONS    := secrets typescript-addon-playwright python-addon-playwright shell-addon
# Add-ons layered onto a real host project together (tests/overlays.sh)
OVERLAYS  := overlay-python-playwright overlay-playwright-both
T         ?= python

.DEFAULT_GOAL := help
.PHONY: help check lint format init-test test test-all test-plain hooks commit-check
# convco from the nixpkgs revision this repo's flake.lock pins
CONVCO    := nix --option warn-dirty false run --inputs-from . nixpkgs\#convco --
RANGE     ?= origin/main..HEAD

help: ## List the targets
	@awk 'BEGIN {FS = ":.*## "} /^[a-zA-Z0-9_-]+:.*## / {printf "  \033[1m%-12s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)

check: ## Evaluate every template in a temp copy (fast, builds nothing)
	@for t in $(TEMPLATES); do \
	  tmp=$$(mktemp -d); cp -R templates/$$t/. $$tmp; \
	  if (cd $$tmp && $(DEVENV) info >/dev/null 2>&1); then echo "ok    $$t"; else echo "FAIL  $$t"; rm -rf $$tmp; exit 1; fi; \
	  rm -rf $$tmp; \
	done
	DEVENV="$(DEVENV)" tests/secrets.sh check
	DEVENV="$(DEVENV)" tests/typescript-addon-playwright.sh check
	DEVENV="$(DEVENV)" tests/python-addon-playwright.sh check
	DEVENV="$(DEVENV)" tests/shell-addon.sh check
	@for o in $(OVERLAYS); do DEVENV="$(DEVENV)" tests/overlays.sh $${o#overlay-} check || exit 1; done

lint: ## Check Nix formatting, statix, deadnix, ShellCheck, the CI workflows, template registration and tool versions
	nix fmt -- --ci
	nix run nixpkgs#statix -- check .
	nix run nixpkgs#deadnix -- --fail .
	nix run nixpkgs#actionlint -- .github/workflows/*.yml templates/*/.github/workflows/*.yml
	nix run nixpkgs#shellcheck -- -S warning tests/*.sh templates/*/scripts/*.sh
	TEMPLATES="$(TEMPLATES)" ADDONS="$(ADDONS)" OVERLAYS="$(OVERLAYS)" tests/registry.sh
	tests/versions.sh

format: ## Format the Nix files
	nix fmt

hooks: ## Install this repo's commit-msg hook, which checks Conventional Commits with convco
	printf '%s\n' '#!/bin/sh' '# Installed by make hooks: commit messages follow Conventional Commits' \
	  'exec nix --option warn-dirty false run --inputs-from . nixpkgs#convco -- check --from-stdin --strip <"$$1"' >.git/hooks/commit-msg
	chmod +x .git/hooks/commit-msg

commit-check: ## Check commit messages are Conventional Commits (RANGE=<rev-range>, default origin/main..HEAD)
	$(CONVCO) check $(RANGE)

init-test: ## nix flake init each template and check the files (git add new files first)
	tests/flake-init.sh

test: ## Run one template's real workflow: make test T=python
	DEVENV="$(DEVENV)" tests/run.sh $(T)

test-plain: ## Run a template's `make ci` without devenv, with Nix-provided tools: make test-plain T=rust
	tests/plain.sh $(T)

test-all: ## Run every template's workflow
	@for t in $(TEMPLATES) $(ADDONS) $(OVERLAYS); do DEVENV="$(DEVENV)" tests/run.sh $$t || exit 1; done
