import { createNote, listNotes } from "../../../lib/db";
import { notesHandlers } from "../../../lib/notes-handlers";

const handlers = notesHandlers({ create: createNote, list: listNotes });

export const GET = handlers.get;
export const POST = handlers.post;
