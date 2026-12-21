# Playwright add-on

This add-on puts a pinned Playwright Test project in `.playwright/` so it can be added to an existing app without replacing its root package manifest, lockfile, Makefile, or devenv configuration. It also includes a direct `playwright` automation example. To start a pure browser automation repository, initialize `base` and apply this add-on there.

## Add it to a project

From the root of a project that uses devenv:

```sh
nix flake init -t github:ebaker/nix-devenv-templates#playwright
```

This writes `devenv.playwright.nix`, `.playwright/`, and this guide. Existing projects should merge any same-named files themselves before initializing. Add the module to the project's existing `devenv.nix`:

```nix
{ ... }:
{
  imports = [ ./devenv.playwright.nix ];
  # Keep existing project settings here.
}
```

If it already has an `imports` list, add this module to it. From a fresh project, initialize Git and run `devenv update`, then commit the generated `devenv.lock`. Install the nested project dependencies once:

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

## Browser and platform notes

The Playwright packages are pinned to the same version in `.playwright/package.json`. On Linux, importing `devenv.playwright.nix` supplies Node 26 LTS and the Chromium-only browser bundle from `pkgs.playwright-driver.browsers-chromium`. The module checks that the npm package version matches the Nix driver version and fails evaluation if they drift. Update both versions together and commit the generated package lock.

Outside devenv, install Node.js 26 and a compatible browser. Run `npm --prefix .playwright install` followed by `npm --prefix .playwright exec -- playwright install chromium`, then run the test command. On Linux, Playwright may also require OS libraries; `npm --prefix .playwright exec -- playwright install --with-deps chromium` can install them on supported distributions when run with suitable privileges. The default test is headless; headed runs need a display server.

On macOS, `tests/playwright.sh` installs the matching Chromium build before running the add-on test; this happens automatically as part of `make test T=playwright` or `make test-all`. In an initialized project, run `npm --prefix .playwright exec -- playwright install chromium` once before the first test; the browser is cached in your user directory. The devenv module leaves browser selection to Playwright on macOS. On Linux, the matching Nix browser bundle is selected automatically. Other operating systems and remote browser connections are not configured here. Do not browse untrusted sites with a privileged or credential-bearing browser profile.
