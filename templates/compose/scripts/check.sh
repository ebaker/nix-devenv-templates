#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ambient="$(mktemp -d)"
trap 'rm -rf "$ambient"' EXIT

if ! command -v docker >/dev/null 2>&1 || ! docker compose version >/dev/null 2>&1; then
  echo "Docker Compose v2 is required for static configuration checks" >&2
  exit 1
fi

# These files and variables would redirect an implicit Compose invocation.
cat >"$ambient/compose.yaml" <<'EOF'
services:
  unrelated:
    image: invalid/ambient-override
EOF
cat >"$ambient/compose.override.yaml" <<'EOF'
services:
  also-unrelated:
    image: invalid/automatic-override
EOF
echo 'HTTP_PORT=65432' >"$ambient/.env"
echo 'HTTP_PORT=65431' >"$ambient/ambient.env"

validate() {
  local expected_port="$1"
  shift
  local config

  config="$(
    cd "$ambient"
    env -i "PATH=$PATH" "HOME=${HOME:-/tmp}" "$@" docker --context default compose \
      --project-directory "$root" \
      --file "$root/compose.yaml" \
      --project-name static-check \
      --env-file "$root/.env.example" \
      config --format json
  )"

  EXPECTED_PORT="$expected_port" CONFIG_JSON="$config" python3 - <<'PY'
import json
import os

config = json.loads(os.environ["CONFIG_JSON"])
expected_port = os.environ["EXPECTED_PORT"]
assert set(config["services"]) == {"web"}, config["services"].keys()
web = config["services"]["web"]
assert web["image"] == "busybox:1.38.0", web["image"]
assert web["user"] == "65534:65534", web["user"]
assert web["read_only"] is True
assert "no-new-privileges:true" in web["security_opt"]
assert "ALL" in web["cap_drop"]
assert any("/healthz" in item for item in web["healthcheck"]["test"])
assert len(web["ports"]) == 1
port = web["ports"][0]
assert port["host_ip"] == "127.0.0.1", port
assert port["target"] == 8080, port
assert port["published"] == expected_port, port
volume = next(item for item in web["volumes"] if item["target"] == "/tmp")
assert volume["type"] == "volume" and volume["source"] == "web-content", volume
assert "web-content" in config["volumes"]
PY
}

# Prove the example env file, fallback, explicit override, and hostile ambient
# Compose settings all resolve through explicit file, project, and env flags.
validate 8080
validate 8080 HTTP_PORT= COMPOSE_FILE="$ambient/compose.yaml" COMPOSE_PROJECT_NAME=ambient-project COMPOSE_ENV_FILES="$ambient/ambient.env"
validate 9091 HTTP_PORT=9091
validate 9091 HTTP_PORT=9091 COMPOSE_FILE="$ambient/compose.yaml" COMPOSE_PROJECT_NAME=ambient-project COMPOSE_ENV_FILES="$ambient/ambient.env"

echo "Compose configuration checks passed"
