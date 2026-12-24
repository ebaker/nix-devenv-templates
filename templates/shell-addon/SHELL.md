# Shell scripts

This add-on provides ShellCheck and shfmt in the project's devenv shell. It works with any host template and keeps the host's Makefile, CI workflow, and other shared files intact.

Added from the [`shell-addon` add-on](https://github.com/ebaker/nix-devenv-templates/tree/main/templates/shell-addon) in nix-devenv-templates.

## Add it to a project

From the project root, initialize the add-on from the same template source used for the host project:

```sh
nix flake init -t github:ebaker/nix-devenv-templates#shell-addon
```

If either add-on file already exists, merge its contents manually; `nix flake init` will not overwrite conflicting files.

Add this attribute to the returned module configuration in the existing `devenv.nix`:

```nix
imports = [ ./devenv.shell.nix ];
```

If `devenv.nix` already has an `imports` list, add the path to that list. Keep the existing module body and project configuration. Enter the devenv shell with `direnv allow` or `devenv shell`.

Tell coding agents about the add-on: the host project's `AGENTS.md` does not mention it. Add a line such as: "Shell scripts: see `SHELL.md`; write POSIX sh unless Bash is needed, and check scripts with `make shell-check`."

## Checks and formatting

Choose the script paths intentionally. `shfmt -d` checks formatting without changing files; `shfmt -w` formats them. ShellCheck's `-s` option makes the shell dialect explicit. Prefer POSIX sh, as these examples do:

```sh
shellcheck -s sh scripts/*.sh
shfmt -d -i 2 -ci scripts/*.sh
```

For Bash scripts, use `shellcheck -s bash` and the same shfmt command. Do not pass a mixed set of POSIX sh and Bash scripts to one ShellCheck invocation with a single dialect. Use explicit files or separate globs when a project contains both.

Add a thin target to the host's existing Makefile and include it in its current `ci` target. For example:

```make
.PHONY: shell-check
shell-check: ## Check shell scripts
	$(RUN) shellcheck -s sh scripts/*.sh
	$(RUN) shfmt -d -i 2 -ci scripts/*.sh

ci: shell-check
```

Adapt the paths and dialect to the project's scripts. Keep the Makefile as a command wrapper; the tools are supplied by the imported devenv module. `$(RUN)` is the devenv wrapper the template Makefiles define, so the target also works outside the devenv shell.

## Without devenv

Install ShellCheck and shfmt with the system package manager. The same Make targets work when both tools are on `PATH`; the add-on is only needed to provide them through Nix.

## Guidance for scripts and agents

- Write POSIX `sh` by default. Use Bash only when a script needs Bash-specific features, such as arrays.
- Make the shebang match the chosen dialect: `#!/bin/sh` for POSIX sh or `#!/usr/bin/env bash` for Bash.
- Keep scripts small, quote expansions, and use explicit error handling. Avoid relying on the caller's current directory unless the command documents that requirement.
- Run ShellCheck with the script's actual dialect and run shfmt on every changed shell script.
- Do not add shell lint commands to `make ci` unless the project has shell scripts to check.

## Optional: Bats tests

Bats is useful when a script's behavior needs tests. It is not installed by this add-on. Add `pkgs.bats` to the existing `packages` list in `devenv.nix` (append it to that list if the host already declares packages):

```nix
packages = [
  # Keep the host project's existing packages here.
  pkgs.bats
];
```

Create a `tests/example.bats` file:

```bash
#!/usr/bin/env bats

@test "example script prints its greeting" {
  run sh scripts/greet.sh
  [ "$status" -eq 0 ]
  [ "$output" = "hello" ]
}
```

Run the tests with `bats tests`. Add that command to the host's existing `ci` target when the tests are part of routine validation. Keep Bats optional for projects that only need static checks.
