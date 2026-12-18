import assert from "node:assert/strict";
import { test } from "node:test";
import type { Note } from "./db.ts";
import { notesHandlers } from "./notes-handlers.ts";

function memoryStore() {
  const notes: Note[] = [];
  return {
    create: async (text: string) => {
      const note = {
        created_at: new Date().toISOString(),
        id: notes.length + 1,
        text,
      };
      notes.unshift(note);
      return note;
    },
    list: async () => notes,
  };
}

function post(body: string) {
  return new Request("http://localhost/api/notes", {
    body,
    headers: { "content-type": "application/json" },
    method: "POST",
  });
}

test("GET returns the stored notes", async () => {
  const store = memoryStore();
  await store.create("one");
  const response = await notesHandlers(store).get();
  assert.equal(response.status, 200);
  assert.deepEqual(
    ((await response.json()) as Note[]).map((note) => note.text),
    ["one"],
  );
});

test("POST stores a valid note and returns 201", async () => {
  const store = memoryStore();
  const response = await notesHandlers(store).post(
    post('{"text":"  hello  "}'),
  );
  assert.equal(response.status, 201);
  assert.equal(((await response.json()) as Note).text, "hello");
  assert.equal((await store.list()).length, 1);
});

test("POST rejects invalid input with 400 and stores nothing", async () => {
  const store = memoryStore();
  const handlers = notesHandlers(store);
  for (const body of ["{}", '{"text":""}', "not json"]) {
    const response = await handlers.post(post(body));
    assert.equal(response.status, 400);
    assert.ok(((await response.json()) as { error: string }).error);
  }
  assert.equal((await store.list()).length, 0);
});
