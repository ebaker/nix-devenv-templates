# TypeScript Playwright add-on

This add-on puts a pinned Playwright Test project in `.typescript-playwright/` so it can be added to an existing app without replacing its root package manifest, lockfile, Makefile, or devenv configuration. It also includes a direct `playwright` automation example. To start a pure browser automation repository, initialize `base` and apply this add-on there.

Added from the [`typescript-playwright-addon` add-on](https://github.com/ebaker/nix-devenv-templates/tree/main/templates/typescript-playwright-addon) in nix-devenv-templates.

## Add it to a project

From the root of a project that uses devenv:

```sh
nix flake init -t github:ebaker/nix-devenv-templates#typescript-playwright-addon
```

This writes `devenv.typescript-playwright.nix`, `.typescript-playwright/`, and this guide. Existing projects should merge any same-named files themselves before initializing. Add the module to the project's existing `devenv.nix`:

```nix
{ ... }:
{
  imports = [ ./devenv.typescript-playwright.nix ];
  # Keep existing project settings here.
}
```

If it already has an `imports` list, add this module to it. From a fresh project, initialize Git and run `devenv update`, then commit the generated `devenv.lock`. Install the nested project dependencies once. They use npm, which ships with Node, so the add-on does not depend on the host project's package manager:

```sh
npm --prefix .typescript-playwright install
npm --prefix .typescript-playwright run typecheck
npm --prefix .typescript-playwright test
```

Commit the generated `.typescript-playwright/package-lock.json` for reproducible installs.

On macOS, run `npm --prefix .typescript-playwright exec -- playwright install chromium` once before the first test; the browser is cached in your user directory.

Tell coding agents about the add-on: the host project's `AGENTS.md` does not mention it. Add a line such as: "Browser tests: see `TYPESCRIPT-PLAYWRIGHT.md`; specs live in `.typescript-playwright/tests/` and run with `make test-browser`."

## Test an application

The included test checks a local in-memory page, so it works without network access or a running application. Add specs under `.typescript-playwright/tests/`. For an app that needs a server, configure Playwright's `webServer` in `.typescript-playwright/playwright.config.ts`, or use a configured base URL and start the app separately. Keep app-specific setup in the consuming project.

To run a one-off script instead of the test runner:

```sh
npm --prefix .typescript-playwright run automation
```

## Integrate with project CI

Keep the project's existing CI workflow and `make ci` entry point. Add a focused target such as `test-browser` to the root Makefile that runs the nested type check and Playwright tests, then call that target from the project's existing `make ci` target. For example:

```make
.PHONY: test-browser
test-browser: ## Type-check and run the Playwright tests
	$(RUN) npm --prefix .typescript-playwright ci --no-audit --no-fund
	$(RUN) npm --prefix .typescript-playwright run typecheck
	$(RUN) npm --prefix .typescript-playwright test
```

`$(RUN)` is the devenv wrapper the template Makefiles define, so the target also works outside the devenv shell.

Preserve the project's existing CI checks when updating its `ci` target. Keep the workflow calling `make ci` inside the project's devenv environment. On Linux, the imported module supplies the matching Nix Chromium bundle, so CI does not need a separate browser download. If tests need the application server, start it through the existing CI or test target, or configure Playwright `webServer`; do not create a second provider-specific workflow for this add-on.

## Without devenv

Install Node.js (the major version `devenv.typescript-playwright.nix` uses) and a compatible browser. Run `npm --prefix .typescript-playwright install` followed by `npm --prefix .typescript-playwright exec -- playwright install chromium`, then run the test command. On Linux, Playwright may also require OS libraries; `npm --prefix .typescript-playwright exec -- playwright install --with-deps chromium` can install them on supported distributions when run with suitable privileges. CI without devenv needs the same steps.

## Browser and platform notes

- The Playwright packages are pinned to the same version in `.typescript-playwright/package.json`. On Linux, importing `devenv.typescript-playwright.nix` supplies Node and the Chromium-only browser bundle from `pkgs.playwright-driver.browsers-chromium`. The module checks that the npm package version matches the Nix driver version and fails evaluation if they drift. Update both versions together and commit the generated package lock.
- On macOS, the devenv module leaves browser selection to Playwright; on Linux, the matching Nix browser bundle is selected automatically. Other operating systems and remote browser connections are not configured here.
- The default test is headless; headed runs need a display server.
- Do not browse untrusted sites with a privileged or credential-bearing browser profile.
