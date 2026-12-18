import assert from "node:assert/strict";
import { test } from "node:test";
import { hello } from "./index.ts";

test("hello", () => {
  assert.equal(hello("world"), "hello world");
});
