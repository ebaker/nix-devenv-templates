import assert from "node:assert/strict";
import { after, test } from "node:test";
import { closePool, createNote, listNotes } from "../lib/db.ts";

// Integration tests: need Postgres with the migrations applied (`make test-db` does both).
const marker = `db test ${Date.now()}`;

after(async () => {
  const { Pool } = await import("pg");
  const pool = new Pool({ connectionString: process.env.DATABASE_URL });
  await pool.query("delete from notes where text like $1", [`${marker}%`]);
  await pool.end();
  await closePool();
});

test("a created note comes back with an id and a timestamp", async () => {
  const note = await createNote(`${marker} a`);
  assert.equal(note.text, `${marker} a`);
  assert.ok(Number.isInteger(note.id));
  assert.ok(note.created_at);
});

test("notes are listed newest first", async () => {
  const first = await createNote(`${marker} first`);
  const second = await createNote(`${marker} second`);
  const ids = (await listNotes()).map((note) => note.id);
  assert.ok(ids.indexOf(second.id) < ids.indexOf(first.id));
});
