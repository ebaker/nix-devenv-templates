#!/usr/bin/env bash
# Test the Docker Compose add-on on top of a freshly initialized base project. Docker comes from the
# system, as the add-on's guide requires.
# check: initialization only. test: also the merged development and production configuration and, when
# a Docker daemon is reachable, both stacks in a disposable Compose project.
# Env: DOCKER_TEST_CONTEXT (default `default`), SKIP_DOCKER=1 to skip everything that needs Docker,
# REQUIRE_DOCKER=1 to fail instead of skipping when Docker is missing or unreachable.
set -euo pipefail

mode="${1:-test}"
if [[ "$mode" != check && "$mode" != test ]]; then echo "usage: tests/docker-compose-addon.sh [check|test]" >&2; exit 2; fi
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
context="${DOCKER_TEST_CONTEXT:-default}"
tmp="$(mktemp -d)"
project="$tmp/project"
compose_project="compose-addon-test-$$-${RANDOM}"
started=0
mkdir -p "$project" "$tmp/before"

# Compose for the disposable project, with ambient COMPOSE_* and HTTP_BIND settings removed.
compose() { # compose-file... -- compose-args...
  local files=()
  while [[ "$1" != -- ]]; do files+=(-f "$1"); shift; done
  shift
  env -u COMPOSE_FILE -u COMPOSE_PROJECT_NAME -u COMPOSE_PROFILES -u COMPOSE_ENV_FILES -u HTTP_BIND HTTP_PORT=0 \
    docker --context "$context" compose --project-directory "$project" --project-name "$compose_project" "${files[@]}" "$@"
}
dev=(compose.yaml compose.override.yaml --)
prod=(compose.yaml compose.production.yaml --)

cleanup() {
  local status=$?
  trap - EXIT
  if (( started )); then
    if (( status != 0 )); then
      compose "${prod[@]}" ps >&2 || true
      compose "${prod[@]}" logs --tail=40 >&2 || true
    fi
    compose "${prod[@]}" down --volumes --remove-orphans >/dev/null 2>&1 || {
      echo "FAIL: could not remove disposable Compose project $compose_project" >&2
      status=1
    }
  fi
  rm -rf "$tmp"
  exit "$status"
}
trap cleanup EXIT

skip() { # reason
  if [[ "${REQUIRE_DOCKER:-0}" == 1 ]]; then
    echo "FAIL: REQUIRE_DOCKER=1 but $1" >&2
    exit 1
  fi
  echo "PASS Docker Compose add-on $2 (skipped the rest: $1)"
  exit 0
}

cd "$project"
git init -q .
nix flake init -t "$root#base" >/dev/null
cp -R "$project/." "$tmp/before/"
git add -A
git -c user.name=test -c user.email=test@example.com commit -q --no-verify -m baseline

nix flake init -t "$root#docker-compose-addon" >/dev/null
for file in .envrc .gitignore .gitattributes .editorconfig README.md AGENTS.md CLAUDE.md Makefile devenv.nix devenv.yaml .github/workflows/ci.yml; do
  cmp -s "$tmp/before/$file" "$file" || { echo "Docker Compose add-on changed existing $file" >&2; exit 1; }
done
for file in compose.yaml compose.override.yaml compose.production.yaml .env.example DOCKER-COMPOSE.md; do
  [[ -s "$file" ]] || { echo "Docker Compose add-on file $file is missing" >&2; exit 1; }
done
git check-ignore -q .env || { echo "the host project does not ignore .env" >&2; exit 1; }
cp .env.example .env # the guide's first step
if [[ "$mode" == check ]]; then
  echo "PASS Docker Compose add-on overlay initialization"
  exit 0
fi

if [[ "${SKIP_DOCKER:-0}" == 1 && "${REQUIRE_DOCKER:-0}" != 1 ]]; then skip "SKIP_DOCKER=1" "initialization"; fi
docker compose version >/dev/null 2>&1 || skip "the system has no Docker CLI with the Compose plugin" "initialization"

echo "== merged development and production configuration (no daemon needed)"
compose "${dev[@]}" config --quiet
compose "${prod[@]}" config --quiet
jq() { nix --option warn-dirty false run --inputs-from "$root" nixpkgs#jq -- "$@"; }
assert() { # description jq-filter json
  jq -e "$2" >/dev/null <<<"$3" || { echo "FAIL: $1" >&2; exit 1; }
}
dev_json="$(compose "${dev[@]}" config --format json)"
prod_json="$(compose "${prod[@]}" config --format json)"
for name in development production; do
  if [[ "$name" == development ]]; then json="$dev_json"; else json="$prod_json"; fi
  assert "$name: one service, web" '.services | keys == ["web"]' "$json"
  assert "$name: unprivileged, init, read-only, no capabilities" \
    '.services.web | .user == "65534:65534" and .init == true and .read_only == true and (.cap_drop | index("ALL")) and (.security_opt | index("no-new-privileges:true"))' "$json"
  assert "$name: port bound to 127.0.0.1" '.services.web.ports | length == 1 and .[0].host_ip == "127.0.0.1" and .[0].target == 8080' "$json"
  assert "$name: healthcheck and named volume" '(.services.web.healthcheck.test | tostring | test("healthz")) and (.services.web.volumes[0].type == "volume")' "$json"
  assert "$name: APP_ENV" ".services.web.environment.APP_ENV == \"$name\"" "$json"
done
assert "development: no restart policy" '.services.web.restart == null' "$dev_json"
assert "production: restart and log rotation" \
  '.services.web | .restart == "unless-stopped" and .logging.driver == "local"' "$prod_json"

docker --context "$context" info >/dev/null 2>&1 || skip "Docker context '$context' is not reachable" "configuration"

fetch() { # compose-file... -- path: GET a path from the running service
  local files=() port
  while [[ "$1" != -- ]]; do files+=("$1"); shift; done
  port="$(compose "${files[@]}" -- port web 8080)"
  curl --fail --silent --show-error --retry 5 --retry-delay 1 --retry-connrefused --max-time 2 "http://127.0.0.1:${port##*:}$2"
}

echo "== development stack (disposable project $compose_project, context $context)"
started=1
compose "${dev[@]}" up --detach --wait --wait-timeout 60
fetch "${dev[@]}" / | grep -F 'Hello from Docker Compose (development)'
compose "${dev[@]}" exec --no-TTY web sh -c "printf 'persisted\\n' > /tmp/persistence-check"

echo "== down keeps the named volume"
compose "${dev[@]}" down
compose "${dev[@]}" up --detach --wait --wait-timeout 60
fetch "${dev[@]}" /persistence-check | grep -Fx persisted
compose "${dev[@]}" down

echo "== production stack"
compose "${prod[@]}" up --detach --wait --wait-timeout 60
fetch "${prod[@]}" / | grep -F 'Hello from Docker Compose (production)'

echo "== production settings applied to the running container"
container="$(compose "${prod[@]}" ps --quiet web)"
assert "production container: restart, logging, hardening" \
  '.[0] | .Config.User == "65534:65534" and (.HostConfig | .RestartPolicy.Name == "unless-stopped" and .LogConfig.Type == "local" and .ReadonlyRootfs == true and .Init == true and (.CapDrop | index("ALL")) and (.SecurityOpt | index("no-new-privileges:true")) and .PortBindings["8080/tcp"][0].HostIp == "127.0.0.1")' \
  "$(docker --context "$context" inspect "$container")"

echo "PASS Docker Compose add-on configuration and runtime"
