import { Pool } from "pg";

export type Note = { id: number; text: string; created_at: string };

// One pool per process, kept on globalThis so `next dev` hot reloads do not open a new one each time.
// It is created on first use, so importing this file (for example during `next build`) needs no database.
const globalForPool = globalThis as unknown as { pool?: Pool };

function getPool(): Pool {
  if (!globalForPool.pool) {
    const connectionString = process.env.DATABASE_URL;
    if (!connectionString) {
      throw new Error(
        "DATABASE_URL is not set (run `make setup`, or copy .env.example to .env)",
      );
    }
    globalForPool.pool = new Pool({ connectionString });
  }
  return globalForPool.pool;
}

export async function listNotes(): Promise<Note[]> {
  const { rows } = await getPool().query<Note>(
    "select id, text, created_at from notes order by id desc",
  );
  return rows;
}

export async function createNote(text: string): Promise<Note> {
  const { rows } = await getPool().query<Note>(
    "insert into notes (text) values ($1) returning id, text, created_at",
    [text],
  );
  return rows[0] as Note;
}

export async function closePool(): Promise<void> {
  await globalForPool.pool?.end();
  globalForPool.pool = undefined;
}
