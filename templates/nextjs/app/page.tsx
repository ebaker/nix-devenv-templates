import { connection } from "next/server";
import { Suspense } from "react";
import { listNotes } from "../lib/db";
import { AddNote } from "./add-note";

// With cacheComponents, data read at request time (the database) must sit inside <Suspense>,
// so the rest of the page is served immediately, and connection() marks it as request-time work.
async function Notes() {
  await connection();
  const notes = await listNotes();
  return (
    <ul>
      {notes.map((note) => (
        <li key={note.id}>{note.text}</li>
      ))}
    </ul>
  );
}

export default function Home() {
  return (
    <main>
      <h1>Notes</h1>
      <AddNote />
      <Suspense fallback={<p>Loading notes…</p>}>
        <Notes />
      </Suspense>
    </main>
  );
}
