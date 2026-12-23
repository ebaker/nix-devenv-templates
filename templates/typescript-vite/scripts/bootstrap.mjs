// Scaffolds the current official create-vite React + TypeScript starter and adds this template's layers.
// Run it once with `make bootstrap`. It refuses to run again once vitest is installed (step 3), so it
// cannot overwrite a bootstrapped project. A run that failed before that point is safe to repeat; it
// stops when generated files change shape.
// Env: CREATE_VITE_VERSION (default "latest") selects a create-vite release.
import { execFileSync } from "node:child_process";
import {
  cpSync,
  existsSync,
  mkdtempSync,
  readdirSync,
  readFileSync,
  rmSync,
  writeFileSync,
} from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";

// vitest is added in step 3, so its presence means a previous run got that far
if (
  existsSync("package.json") &&
  JSON.parse(readFileSync("package.json", "utf8")).devDependencies?.vitest
) {
  console.error(
    "package.json already lists vitest: this project is already bootstrapped.",
  );
  process.exit(1);
}

const fail = (message) => {
  throw new Error(message);
};
const run = (command, args, options = {}) =>
  execFileSync(command, args, { stdio: "inherit", ...options });

const version = process.env.CREATE_VITE_VERSION ?? "latest";
const pnpmPin = {
  name: "pnpm",
  version: ">=12.0.0 <13.0.0",
  onFail: "download",
};
const tmp = mkdtempSync(join(tmpdir(), "create-vite-"));
const generated = join(tmp, "app");
let failed = false;

try {
  console.log(`1/4 Scaffolding with create-vite@${version}`);
  try {
    run(
      "pnpm",
      [
        "dlx",
        `create-vite@${version}`,
        "app",
        "--template",
        "react-ts",
        "--no-interactive",
      ],
      { cwd: tmp },
    );
  } catch {
    fail(
      "create-vite failed. Check your network and whether its flags changed (`pnpm dlx create-vite@latest --help`).\n" +
        "To use an older release: CREATE_VITE_VERSION=<version> make bootstrap",
    );
  }

  console.log("2/4 Merging and patching generated files");
  const required = [
    "package.json",
    "index.html",
    "src/main.tsx",
    "src/App.tsx",
    "vite.config.ts",
    "tsconfig.app.json",
  ];
  for (const file of required) {
    if (!existsSync(join(generated, file)))
      fail(
        `create-vite did not produce ${file}; review its new React TypeScript template shape`,
      );
  }
  for (const name of readdirSync(generated)) {
    if (!["package.json", "README.md"].includes(name))
      cpSync(join(generated, name), name, {
        force: false,
        errorOnExist: false,
        recursive: true,
      });
  }

  const pkgPath = existsSync("package.json")
    ? "package.json"
    : join(generated, "package.json");
  const pkg = JSON.parse(readFileSync(pkgPath, "utf8"));
  if (
    !pkg.dependencies?.react ||
    !pkg.dependencies?.["react-dom"] ||
    !pkg.devDependencies?.vite ||
    !pkg.devDependencies?.typescript ||
    !pkg.devDependencies?.["@vitejs/plugin-react"]
  ) {
    fail(
      "create-vite package.json changed shape; expected React, React DOM, Vite, its React plugin and TypeScript dependencies",
    );
  }
  const keep = new Set([
    "@types/react",
    "@types/react-dom",
    "@vitejs/plugin-react",
    "typescript",
    "vite",
  ]);
  pkg.devDependencies = Object.fromEntries(
    Object.entries(pkg.devDependencies).filter(([name]) => keep.has(name)),
  );
  pkg.devDependencies.typescript = "7.1.2";
  pkg.name = "my-project";
  // Pin pnpm by major in devEngines (pnpm records the exact version in pnpm-lock.yaml); keep in step with README
  // and tests/versions.sh. An exact packageManager for the running pnpm major is replaced by the range.
  const pnpmMajor = pnpmPin.version.match(/^>=(\d+)\./)[1];
  if (
    pkg.packageManager !== undefined &&
    !String(pkg.packageManager).startsWith(`pnpm@${pnpmMajor}.`)
  )
    fail(
      `create-vite set packageManager to "${pkg.packageManager}"; expected pnpm ${pnpmMajor}.x. Reconcile it with this template's devEngines pnpm pin`,
    );
  if (
    pkg.devEngines?.packageManager &&
    JSON.stringify(pkg.devEngines.packageManager) !== JSON.stringify(pnpmPin)
  )
    fail(
      "create-vite package.json now sets devEngines.packageManager; reconcile it with this template's pnpm pin",
    );
  delete pkg.packageManager;
  pkg.devEngines = { ...pkg.devEngines, packageManager: pnpmPin };
  pkg.scripts = {
    ...pkg.scripts,
    test: "vitest run --environment jsdom",
    typecheck: "tsc -b",
    build: "tsc -b && vite build",
    lint: "biome check",
    format: "biome check --write",
  };
  writeFileSync("package.json", `${JSON.stringify(pkg, null, 2)}\n`);

  if (!existsSync("src/App.test.tsx"))
    writeFileSync(
      "src/App.test.tsx",
    'import { fireEvent, render, screen } from "@testing-library/react";\nimport { expect, test } from "vitest";\nimport App from "./App";\n\ntest("increments the starter counter", () => {\n  render(<App />);\n\n  fireEvent.click(screen.getByRole("button", { name: "Count is 0" }));\n\n  expect(screen.getByRole("button", { name: "Count is 1" })).toBeTruthy();\n});\n',
    );

  console.log("3/4 Installing Biome and React test dependencies");
  run("pnpm", [
    "add",
    "-D",
    "@biomejs/biome",
    "@testing-library/dom",
    "@testing-library/react",
    "@types/node",
    "jsdom",
    "vitest",
  ]);

  console.log("4/4 Formatting and checking the generated project");
  run("pnpm", [
    "exec",
    "biome",
    "check",
    "--write",
    "--vcs-enabled=false",
    "scripts",
    "src",
    "vite.config.ts",
    "package.json",
  ]);
  try {
    run("pnpm", ["run", "typecheck"]);
    run("pnpm", ["run", "lint"]);
    run("pnpm", ["run", "test"]);
    run("pnpm", ["run", "build"]);
  } catch {
    fail(
      "the generated project fails its own checks (output above). Check whether create-vite changed its React TypeScript output.",
    );
  }
} catch (error) {
  console.error(
    `\nbootstrap: ${error instanceof Error ? error.message : String(error)}`,
  );
  process.exitCode = 1;
  failed = true;
} finally {
  rmSync(tmp, { force: true, recursive: true });
}

if (!failed) {
  // The project exists now, so drop the bootstrap instruction from AGENTS.md
  writeFileSync(
    "AGENTS.md",
    readFileSync("AGENTS.md", "utf8").replace(
      /^- A fresh copy of this template is not a project yet.*\n/m,
      "",
    ),
  );
  console.log(
    "Done. Run `make dev` to start the app. Commit the generated files and pnpm-lock.yaml.",
  );
}
