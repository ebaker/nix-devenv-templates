#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
required="${REQUIRE_DOCKER:-0}"
context="${DOCKER_TEST_CONTEXT:-default}"

unavailable() {
  local reason="$1"
  if [[ "$required" == 1 ]]; then
    echo "FAIL: runtime test requires a local Docker daemon: $reason" >&2
    exit 1
  fi
  echo "SKIP: runtime test needs a local Docker daemon: $reason"
  exit 0
}

command -v docker >/dev/null 2>&1 || unavailable "Docker CLI is unavailable"
docker compose version >/dev/null 2>&1 || unavailable "Docker Compose v2 is unavailable"
endpoint="$(docker context inspect "$context" --format '{{.Endpoints.docker.Host}}' 2>/dev/null)" \
  || unavailable "Docker context '$context' does not exist"
case "$endpoint" in
  unix://* | npipe://*) ;;
  *) unavailable "Docker context '$context' is not a local Unix or Windows named-pipe engine" ;;
esac
env -i "PATH=$PATH" "HOME=${HOME:-/tmp}" docker --context "$context" info >/dev/null 2>&1 \
  || unavailable "Docker context '$context' is not reachable"

project="compose-smoke-$(date +%s)-$$-${RANDOM}"
compose_args=(
  --context "$context" compose
  --project-directory "$root"
  --file "$root/compose.yaml"
  --project-name "$project"
  --env-file "$root/.env.example"
)
started=0

compose() {
  env -i "PATH=$PATH" "HOME=${HOME:-/tmp}" HTTP_PORT=0 docker "${compose_args[@]}" "$@"
}

host_port() {
  local mapping
  mapping="$(compose port web 8080)"
  printf '%s\n' "${mapping##*:}"
}

cleanup() {
  local status=$?
  local cleanup_status=0
  trap - EXIT INT TERM
  if (( status != 0 )) && (( started )); then
    echo "Compose smoke test failed; disposable project status and recent logs:" >&2
    compose ps >&2 || true
    compose logs --tail=40 >&2 || true
  fi
  if ! compose down --volumes --remove-orphans; then
    echo "FAIL: cleanup failed for disposable Compose project $project on context $context" >&2
    cleanup_status=1
  fi
  if (( status == 0 && cleanup_status != 0 )); then status=1; fi
  exit "$status"
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

started=1
if ! compose up --detach --wait --wait-timeout 30; then
  exit 1
fi
port="$(host_port)"
[[ "$port" =~ ^[0-9]+$ ]] || { echo "invalid allocated host port: $port" >&2; exit 1; }
curl --fail --silent --show-error --retry 5 --retry-delay 1 --retry-connrefused \
  --max-time 2 "http://127.0.0.1:$port/" | grep -F 'Hello from Docker Compose'
curl --fail --silent --show-error --max-time 2 \
  "http://127.0.0.1:$port/healthz" | grep -Fx 'ready'

# Confirm the unprivileged service can write to its named volume and that the
# data survives normal Compose shutdown and container recreation.
compose exec --no-TTY web sh -c "printf 'persisted\\n' > /tmp/persistence-check"
compose down
if ! compose up --detach --wait --wait-timeout 30; then
  exit 1
fi
port="$(host_port)"
curl --fail --silent --show-error --retry 5 --retry-delay 1 --retry-connrefused \
  --max-time 2 "http://127.0.0.1:$port/persistence-check" | grep -Fx 'persisted'

echo "PASS: Compose runtime and named-volume persistence (project $project)"
