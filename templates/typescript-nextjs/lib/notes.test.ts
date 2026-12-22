import assert from "node:assert/strict";
import { test } from "node:test";
import { parseNote } from "./notes.ts";

test("accepts text and trims it", () => {
  assert.deepEqual(parseNote({ text: "  hello  " }), {
    ok: true,
    text: "hello",
  });
});

test("rejects a body that is not an object", () => {
  assert.equal(parseNote(null).ok, false);
  assert.equal(parseNote("hello").ok, false);
});

test("rejects empty or missing text", () => {
  assert.equal(parseNote({}).ok, false);
  assert.equal(parseNote({ text: "   " }).ok, false);
});

test("rejects text over 500 characters", () => {
  assert.equal(parseNote({ text: "x".repeat(501) }).ok, false);
});
