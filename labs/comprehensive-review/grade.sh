#!/usr/bin/env bash
set -uo pipefail
LAB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${LAB_DIR}/../../lib/common.sh"
source "${LAB_DIR}/../../lib/grade.sh"

grade_init "comprehensive-review"

check_cmd "Network 'beeper-backend' exists with DNS enabled" \
    "beeper-backend missing or DNS disabled" \
    bash -c "[[ \"\$(podman network inspect -f '{{.DNSEnabled}}' beeper-backend 2>/dev/null)\" == 'true' ]]"
check_cmd "Network 'beeper-frontend' exists with DNS enabled" \
    "beeper-frontend missing or DNS disabled" \
    bash -c "[[ \"\$(podman network inspect -f '{{.DNSEnabled}}' beeper-frontend 2>/dev/null)\" == 'true' ]]"
assert_image_exists "beeper-api:v1" "Image beeper-api:v1 exists"
assert_image_exists "beeper-ui:v1" "Image beeper-ui:v1 exists"
assert_container_running "beeper-db" "Container 'beeper-db' is running"
assert_container_running "beeper-api" "Container 'beeper-api' is running"
assert_container_running "beeper-ui" "Container 'beeper-ui' is running"
assert_container_env "beeper-api" "DB_HOST=beeper-db" "beeper-api has DB_HOST=beeper-db"
assert_container_port "beeper-ui" "8080" "8080" "beeper-ui publishes 8080->8080"
check_cmd "beeper-ui is isolated from beeper-backend" \
    "beeper-ui must NOT be attached to beeper-backend" \
    bash -c "! podman inspect -f '{{range \$k,\$v := .NetworkSettings.Networks}}{{println \$k}}{{end}}' beeper-ui | grep -q 'beeper-backend'"
assert_http_ok "http://127.0.0.1:8080/" "Beeper_3Tier_OK" \
    "http://localhost:8080/ serves multi-stage Beeper UI"
assert_http_ok "http://127.0.0.1:8080/api/beeps" '"db_host":"beeper-db"' \
    "http://localhost:8080/api/beeps reaches beeper-api and beeper-db"

grade_finish
