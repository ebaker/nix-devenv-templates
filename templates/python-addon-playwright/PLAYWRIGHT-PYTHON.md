# Python Playwright add-on

This add-on adds a self-contained Python Playwright project in `.playwright-python/`. It does not replace the host project's Python configuration, dependencies, or test runner, and it can coexist with the TypeScript Playwright add-on.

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

Merge that path into an existing `imports` list when needed. The module adds `uv` and, on Linux, Nix's Chromium bundle. It does not select or replace the project's Python version. `.playwright-python/uv.lock` pins the add-on's Python dependencies; keep it committed and use `uv sync --locked` to install them.

## Run tests and automation

The example test navigates to a local data URL, so it needs no application server or external network. The one-off script uses the same Chromium installation:

```sh
uv sync --locked --project .playwright-python
uv run --locked --project .playwright-python pytest .playwright-python/tests
uv run --locked --project .playwright-python python .playwright-python/automation.py
```

Add tests under `.playwright-python/tests/`. The `page` fixture comes from `pytest-playwright`; project-specific server setup belongs in the consuming project.

## Integrate with project CI

Keep the project's existing CI workflow and `make ci` entry point. Add a focused target such as `test-browser` to the root Makefile that synchronizes the locked dependencies and runs the nested tests, then call that target from the project's existing `make ci` target:

```make
.PHONY: test-browser
test-browser:
	uv sync --locked --project .playwright-python
	uv run --locked --project .playwright-python pytest .playwright-python/tests
```

Preserve the project's existing checks when updating `ci`. Its CI workflow should continue to call `make ci` inside devenv. On Linux, the imported module supplies the Nix Chromium bundle, so the job does not need to download a browser. If CI runs without devenv, install Chromium and its required OS libraries using the commands below. Start any application server through the existing CI or test target before running browser tests; keep this integration provider-independent instead of adding a separate workflow for the addon.

## Browser and platform notes

The Python Playwright package and the Nix browser driver must have matching major/minor versions. The devenv module checks this relationship against the consuming project's pinned Nixpkgs input at evaluation, so initialization fails clearly if the package pins drift. Update the Python dependency and generated `uv.lock` together, then update the dependency pin as needed.

On Linux, the module sets `PLAYWRIGHT_BROWSERS_PATH` to the Nix Chromium bundle, avoiding browser downloads and relying on Nix-provided runtime libraries. The add-on selects the `chromium` channel because the Nix bundle provides Chromium but not Playwright's separate headless-shell binary. The test harness exercises this on Linux. On macOS, Playwright uses its normal user browser cache: run `uv run --project .playwright-python playwright install chromium` once before testing. On systems without devenv, install `uv` and use the same commands; on Linux, also install Chromium with `uv run --project .playwright-python playwright install chromium` and ensure the OS libraries required by Playwright are present. Other operating systems and remote browser connections are not configured here.

Do not use a privileged browser profile for untrusted sites.
