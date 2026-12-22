#!/usr/bin/env sh
# Checks a running stack: the API answers, validates input, and stores a note.
# Usage: scripts/smoke.sh   (BASE_URL defaults to http://localhost:3000)
set -eu
base="${BASE_URL:-http://localhost:3000}"
json='content-type: application/json'

curl --retry 30 --retry-connrefused --retry-delay 1 -fsS "$base/api/notes" >/dev/null
curl -fsS -X POST -H "$json" -d '{"text":"hello from the smoke test"}' "$base/api/notes" | grep -q "hello from the smoke test"
curl -fsS "$base/api/notes" | grep -q "hello from the smoke test"
status="$(curl -s -o /dev/null -w '%{http_code}' -X POST -H "$json" -d '{}' "$base/api/notes")"
[ "$status" = 400 ] || { echo "expected 400 for an empty note, got $status" >&2; exit 1; }
echo "smoke ok"
