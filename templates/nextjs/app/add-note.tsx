"use client";

import { useRouter } from "next/navigation";
import { type FormEvent, useState } from "react";

export function AddNote() {
  const router = useRouter();
  const [error, setError] = useState<string | null>(null);

  async function onSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const form = event.currentTarget;
    const response = await fetch("/api/notes", {
      body: JSON.stringify({ text: new FormData(form).get("text") }),
      headers: { "content-type": "application/json" },
      method: "POST",
    });
    if (!response.ok) {
      setError(((await response.json()) as { error: string }).error);
      return;
    }
    setError(null);
    form.reset();
    router.refresh();
  }

  return (
    <form onSubmit={onSubmit}>
      <input aria-label="Note" name="text" required />
      <button type="submit">Add</button>
      {error && <p role="alert">{error}</p>}
    </form>
  );
}
