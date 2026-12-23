# Playwright add-on

This add-on puts a pinned Playwright Test project in `.playwright/` so it can be added to an existing app without replacing its root package manifest, lockfile, Makefile, or devenv configuration. It also includes a direct `playwright` automation example. To start a pure browser automation repository, initialize `base` and apply this add-on there.

## Add it to a project

From the root of a project that uses devenv:

```sh
nix flake init -t github:ebaker/nix-devenv-templates#typescript-addon-playwright
```

This writes `devenv.playwright.nix`, `.playwright/`, and this guide. Existing projects should merge any same-named files themselves before initializing. Add the module to the project's existing `devenv.nix`:

```nix
{ ... }:
{
  imports = [ ./devenv.playwright.nix ];
  # Keep existing project settings here.
}
```

If it already has an `imports` list, add this module to it. From a fresh project, initialize Git and run `devenv update`, then commit the generated `devenv.lock`. Install the nested project dependencies once. They use npm, which ships with Node, so the add-on does not depend on the host project's package manager:

```sh
npm --prefix .playwright install
npm --prefix .playwright run typecheck
npm --prefix .playwright test
```

Commit `.playwright/package-lock.json` in the generated project for reproducible installs. The template itself intentionally has no generated lockfile.

## Test an application

The included test checks a local in-memory page, so it works without network access or a running application. Add specs under `.playwright/tests/`. For an app that needs a server, configure Playwright's `webServer` in `.playwright/playwright.config.ts`, or use a configured base URL and start the app separately. Keep app-specific setup in the consuming project.

To run a one-off script instead of the test runner:

```sh
npm --prefix .playwright run automation
```

## Integrate with project CI

Keep the project's existing CI workflow and `make ci` entry point. Add a focused target such as `test-browser` to the root Makefile that runs the nested type check and Playwright tests, then call that target from the project's existing `make ci` target. For example:

```make
.PHONY: test-browser
test-browser:
	npm --prefix .playwright ci --no-audit --no-fund
	npm --prefix .playwright run typecheck
	npm --prefix .playwright test
```

Preserve the project's existing CI checks when updating its `ci` target. Keep the workflow calling `make ci` inside the project's devenv environment. On Linux, the imported module supplies the matching Nix Chromium bundle, so CI does not need a separate browser download. If CI runs without devenv, install Chromium and its required OS libraries using the commands below. If tests need the application server, start it through the existing CI or test target, or configure Playwright `webServer`; do not create a second provider-specific workflow for this add-on.

## Browser and platform notes

The Playwright packages are pinned to the same version in `.playwright/package.json`. On Linux, importing `devenv.playwright.nix` supplies Node 26 LTS and the Chromium-only browser bundle from `pkgs.playwright-driver.browsers-chromium`. The module checks that the npm package version matches the Nix driver version and fails evaluation if they drift. Update both versions together and commit the generated package lock.

Outside devenv, install Node.js 26 and a compatible browser. Run `npm --prefix .playwright install` followed by `npm --prefix .playwright exec -- playwright install chromium`, then run the test command. On Linux, Playwright may also require OS libraries; `npm --prefix .playwright exec -- playwright install --with-deps chromium` can install them on supported distributions when run with suitable privileges. The default test is headless; headed runs need a display server.

On macOS, `tests/typescript-addon-playwright.sh` installs the matching Chromium build before running the add-on test; this happens automatically as part of `make test T=typescript-addon-playwright` or `make test-all`. In an initialized project, run `npm --prefix .playwright exec -- playwright install chromium` once before the first test; the browser is cached in your user directory. The devenv module leaves browser selection to Playwright on macOS. On Linux, the matching Nix browser bundle is selected automatically. Other operating systems and remote browser connections are not configured here. Do not browse untrusted sites with a privileged or credential-bearing browser profile.
