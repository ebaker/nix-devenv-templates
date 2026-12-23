# Python Playwright add-on

This add-on adds a self-contained Python Playwright project in `.playwright-python/`. It does not replace the host project's Python configuration, dependencies, or test runner, and it can coexist with the TypeScript Playwright add-on.

Added from the [`python-addon-playwright` add-on](https://github.com/ebaker/nix-devenv-templates/tree/main/templates/python-addon-playwright) in nix-devenv-templates.

## Add it to a project

From the root of a devenv project, initialize the add-on:

```sh
nix flake init -t github:ebaker/nix-devenv-templates#python-addon-playwright
```

Import its module in the existing `devenv.nix`:

```nix
{ ... }:
{
  imports = [ ./devenv.playwright-python.nix ];
}
```

Merge that path into an existing `imports` list when needed. The module adds `uv`, a `playwright-python` command, and, on Linux, Nix's Chromium bundle. It does not select or replace the project's Python version. `.playwright-python/uv.lock` pins the add-on's Python dependencies; keep it committed and use `playwright-python sync --locked` to install them.

`playwright-python` is `uv --project .playwright-python` with the host's `UV_PROJECT_ENVIRONMENT` and `VIRTUAL_ENV` cleared, so the add-on always uses its own `.playwright-python/.venv`. This matters in a Python project: devenv points those variables at the project's venv, and a plain `uv sync --project .playwright-python` would replace the project's packages with the add-on's. If the project type-checks with ty, also add `[tool.ty.src] exclude = [".playwright-python"]` to its `pyproject.toml`, because the project's venv does not contain Playwright.

## Run tests and automation

The example test sets the page content directly, so it needs no application server or external network. The one-off script uses the same Chromium installation:

```sh
playwright-python sync --locked
playwright-python run --locked pytest .playwright-python/tests
playwright-python run --locked python .playwright-python/automation.py
```

Add tests under `.playwright-python/tests/`. The `page` fixture comes from `pytest-playwright`; project-specific server setup belongs in the consuming project.

On macOS, Playwright uses its normal user browser cache: run `playwright-python run playwright install chromium` once before testing.

## Integrate with project CI

Keep the project's existing CI workflow and `make ci` entry point. Add a focused target such as `test-browser` to the root Makefile that synchronizes the locked dependencies and runs the nested tests, then call that target from the project's existing `make ci` target:

```make
.PHONY: test-browser
test-browser:
	playwright-python sync --locked
	playwright-python run --locked pytest .playwright-python/tests
```

Preserve the project's existing checks when updating `ci`. Its CI workflow should continue to call `make ci` inside devenv. On Linux, the imported module supplies the Nix Chromium bundle, so the job does not need to download a browser. Start any application server through the existing CI or test target before running browser tests; keep this integration provider-independent instead of adding a separate workflow for the add-on.

## Without devenv

Install `uv` and use the same commands with `uv --project .playwright-python` in place of `playwright-python`. Install Chromium with `uv --project .playwright-python run playwright install chromium`; on Linux, also make sure the OS libraries Playwright requires are present. CI without devenv needs the same steps.

## Browser and platform notes

- The Python Playwright package and the Nix browser driver must have matching major/minor versions. The devenv module checks this against the project's pinned Nixpkgs input at evaluation, so initialization fails clearly if they drift. Update the Python dependency and `uv.lock` together, then update the dependency pin as needed.
- On Linux, the module sets `PLAYWRIGHT_BROWSERS_PATH` to the Nix Chromium bundle, avoiding browser downloads and relying on Nix-provided runtime libraries. The add-on selects the `chromium` channel because the Nix bundle provides Chromium but not Playwright's separate headless-shell binary.
- Other operating systems and remote browser connections are not configured here.
- Do not use a privileged browser profile for untrusted sites.
