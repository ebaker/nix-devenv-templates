import type { Note } from "./db.ts";
import { parseNote } from "./notes.ts";

export type NoteStore = {
  list: () => Promise<Note[]>;
  create: (text: string) => Promise<Note>;
};

// The route handlers as plain functions of a store, so tests can run them without Next or a database.
export function notesHandlers(store: NoteStore) {
  return {
    get: async (): Promise<Response> => Response.json(await store.list()),

    post: async (request: Request): Promise<Response> => {
      const parsed = parseNote(await request.json().catch(() => null));
      if (!parsed.ok) {
        return Response.json({ error: parsed.error }, { status: 400 });
      }
      return Response.json(await store.create(parsed.text), { status: 201 });
    },
  };
}
