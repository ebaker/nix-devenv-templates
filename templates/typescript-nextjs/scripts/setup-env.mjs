// Creates .env from .env.example with a random Postgres password, unless .env already exists.
// If you delete .env later, run `make reset` too: the database volume keeps the old password.
import { randomBytes } from "node:crypto";
import { existsSync, readFileSync, writeFileSync } from "node:fs";

if (!existsSync(".env")) {
  const password = randomBytes(18).toString("base64url");
  const env = readFileSync(".env.example", "utf8")
    .replace("POSTGRES_PASSWORD=postgres", `POSTGRES_PASSWORD=${password}`)
    .replace("postgres:postgres@", `postgres:${password}@`);
  writeFileSync(".env", env);
  console.log("Created .env with a random Postgres password");
}
