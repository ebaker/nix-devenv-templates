// Bootstraps the project: runs the current create-next-app, then adds this template's layers on top
// (Postgres, migrations, Docker, tests). Run it once with `make bootstrap`; afterwards everything is
// plain files you commit, and you can delete this script.
//
// Safe to re-run after a failure: every step skips what is already done. It stops at the first problem
// and says what to check.
//
// Env: CREATE_NEXT_APP_VERSION (default "latest") picks the create-next-app version.
import { execFileSync } from "node:child_process";
import { cpSync, existsSync, mkdtempSync, readdirSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";

// node-pg-migrate is added in step 3, so its presence means a previous run got that far
// (pnpm-lock.yaml is no marker: the devenv shell runs `pnpm install` as soon as a package.json exists)
if (existsSync("package.json") && JSON.parse(readFileSync("package.json", "utf8")).devDependencies?.["node-pg-migrate"]) {
  console.error("package.json already lists node-pg-migrate: this project is already bootstrapped.");
  process.exit(1);
}

const version = process.env.CREATE_NEXT_APP_VERSION ?? "latest";
const run = (command, args) => execFileSync(command, args, { stdio: "inherit" });
const read = (command, args) => execFileSync(command, args, { encoding: "utf8" }).trim();
const fail = (message) => {
  console.error(`\nbootstrap: ${message}`);
  process.exit(1);
};

const pnpmPin = { name: "pnpm", version: ">=12.0.0 <13.0.0", onFail: "download" };

// What this template adds to the generated package.json
const scripts = {
  "db:up": "docker compose up -d --wait db",
  "dev:full": "pnpm run setup && pnpm run db:up && pnpm run migrate && pnpm run dev",
  format: "biome check --write",
  migrate:
    "node --env-file-if-exists=.env node_modules/node-pg-migrate/bin/node-pg-migrate.js up --migrations-dir migrations",
  setup: "node scripts/setup-env.mjs",
  // --disable-warning: the project is not `"type": "module"` (create-next-app does not set it), so Node would warn on every run
  test: "node --disable-warning=MODULE_TYPELESS_PACKAGE_JSON --test lib/*.test.ts",
  "test:db":
    "node --disable-warning=MODULE_TYPELESS_PACKAGE_JSON --env-file-if-exists=.env --test tests/*.test.ts",
  typecheck: "next typegen && tsc --noEmit",
};

const tmp = mkdtempSync(join(tmpdir(), "create-next-app-"));
const generated = join(tmp, "app");

try {
  console.log(`1/5 Scaffolding with create-next-app@${version}`);
  try {
    run("pnpm", [
      "dlx",
      `create-next-app@${version}`,
      generated,
      "--ts",
      "--app",
      "--biome",
      "--empty",
      "--no-tailwind",
      "--use-pnpm",
      "--skip-install",
      "--yes",
      "--import-alias",
      "@/*",
      "--no-agent-feedback",
    ]);
  } catch {
    fail(
      "create-next-app failed. Check your network, and whether its flags changed (`pnpm dlx create-next-app@latest --help`).\n" +
        "To use an older release: CREATE_NEXT_APP_VERSION=<version> make bootstrap  (list: npm view create-next-app versions)",
    );
  }

  console.log("2/5 Merging the generated files with this template");
  // Merged or ours below; everything else is copied unless it already exists here
  const skip = new Set([".git", ".gitignore", "AGENTS.md", "README.md", "next-env.d.ts", "node_modules", "package.json"]);
  for (const name of readdirSync(generated)) {
    if (!skip.has(name)) {
      cpSync(join(generated, name), name, { errorOnExist: false, force: false, recursive: true });
    }
  }

  // package.json: the generated one (or the existing one, on a re-run) plus our scripts and a pinned pnpm
  const pkg = JSON.parse(readFileSync(existsSync("package.json") ? "package.json" : join(generated, "package.json"), "utf8"));
  pkg.name = "my-project";
  // Pin pnpm by major in devEngines (pnpm records the exact version in pnpm-lock.yaml); keep in step with README,
  // Dockerfile and tests/versions.sh. create-next-app writes the exact packageManager of the running pnpm: replace it.
  const pnpmMajor = pnpmPin.version.match(/^>=(\d+)\./)[1];
  if (pkg.packageManager !== undefined && !String(pkg.packageManager).startsWith(`pnpm@${pnpmMajor}.`)) {
    fail(`create-next-app set packageManager to "${pkg.packageManager}"; expected pnpm ${pnpmMajor}.x. Reconcile it with this template's devEngines pnpm pin`);
  }
  if (pkg.devEngines?.packageManager && JSON.stringify(pkg.devEngines.packageManager) !== JSON.stringify(pnpmPin)) {
    fail("create-next-app's package.json now sets devEngines.packageManager; reconcile it with this template's pnpm pin");
  }
  delete pkg.packageManager;
  pkg.devEngines = { ...pkg.devEngines, packageManager: pnpmPin };
  pkg.scripts = { ...pkg.scripts, ...scripts };
  writeFileSync("package.json", `${JSON.stringify(pkg, null, 2)}\n`);

  // next.config.ts: a standalone server for the Docker image, and no X-Powered-By header
  if (!existsSync("next.config.ts")) fail("create-next-app did not produce next.config.ts; add output: \"standalone\" and poweredByHeader: false to your Next config by hand");
  const config = readFileSync("next.config.ts", "utf8");
  if (!config.includes("standalone")) {
    const opening = /NextConfig\s*=\s*\{/;
    if (!opening.test(config)) {
      fail('next.config.ts changed shape; add output: "standalone" and poweredByHeader: false to it by hand, then re-run make bootstrap');
    }
    writeFileSync(
      "next.config.ts",
      config.replace(opening, (match) => `${match}\n  output: "standalone", // a small self-contained server for the Docker image\n  poweredByHeader: false,`),
    );
  }

  // tsconfig.json: our tests and shared code import ".ts" files directly
  let tsconfig;
  try {
    tsconfig = JSON.parse(readFileSync("tsconfig.json", "utf8"));
  } catch {
    fail("tsconfig.json is missing or no longer plain JSON; set compilerOptions.allowImportingTsExtensions to true by hand, then re-run make bootstrap");
  }
  tsconfig.compilerOptions = { ...tsconfig.compilerOptions, allowImportingTsExtensions: true };
  writeFileSync("tsconfig.json", `${JSON.stringify(tsconfig, null, 2)}\n`);

  // AGENTS.md: the template ships without Next.js's agent block, so insert the current upstream one first
  // (next dev re-adds it if missing, which would leave an uncommitted change)
  const ours = readFileSync("AGENTS.md", "utf8");
  if (existsSync(join(generated, "AGENTS.md")) && !ours.includes("BEGIN:nextjs-agent-rules")) {
    writeFileSync("AGENTS.md", `${readFileSync(join(generated, "AGENTS.md"), "utf8").trimEnd()}\n\n${ours}`);
  }
} finally {
  rmSync(tmp, { force: true, recursive: true });
}

// The project exists now, so drop the bootstrap instruction from AGENTS.md
writeFileSync("AGENTS.md", readFileSync("AGENTS.md", "utf8").replace(/^- A fresh copy of this template is not a project yet.*\n/m, ""));

console.log("3/5 Installing dependencies");
run("pnpm", ["add", "pg"]);
run("pnpm", ["add", "-D", "@types/pg", "node-pg-migrate"]);

console.log("4/5 Formatting");
// Only our own files: without git ignore rules Biome would also walk .devenv and node_modules
run("pnpm", ["exec", "biome", "check", "--write", "--vcs-enabled=false", "app", "lib", "scripts", "tests", "biome.json", "next.config.ts", "package.json", "tsconfig.json"]);

console.log("5/5 Checking the result");
try {
  run("pnpm", ["run", "typecheck"]);
  run("pnpm", ["run", "lint"]);
  run("pnpm", ["run", "test"]);
} catch {
  fail(
    "the project was generated but fails its own checks (output above). Next.js has probably changed something this template relies on.\n" +
      "Try an older release: remove the generated files, then CREATE_NEXT_APP_VERSION=<version> make bootstrap",
  );
}

console.log(`
Done (next@${read("pnpm", ["pkg", "get", "dependencies.next"]).replaceAll('"', "")}). Next: make dev (or make up for the whole stack in Docker).

Before you submit or share it:
  - commit everything, including pnpm-lock.yaml
  - remove what a reviewer does not need: scripts/bootstrap.mjs, devenv.nix, devenv.yaml, devenv.lock, .envrc, and AGENTS.md / CLAUDE.md
    (delete AGENTS.md last: next dev re-creates Next.js's block in it)
  - edit README.md and the page title in app/layout.tsx; replace the notes example with your own
  - make sure \`docker compose up --build\` works from a clean clone`);
