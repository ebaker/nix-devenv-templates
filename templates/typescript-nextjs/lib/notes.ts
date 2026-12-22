export type ParsedNote =
  | { ok: true; text: string }
  | { ok: false; error: string };

export function parseNote(body: unknown): ParsedNote {
  if (typeof body !== "object" || body === null) {
    return { error: "body must be a JSON object", ok: false };
  }
  const text = (body as { text?: unknown }).text;
  if (typeof text !== "string" || text.trim() === "") {
    return { error: "text is required", ok: false };
  }
  if (text.length > 500) {
    return { error: "text must be at most 500 characters", ok: false };
  }
  return { ok: true, text: text.trim() };
}
