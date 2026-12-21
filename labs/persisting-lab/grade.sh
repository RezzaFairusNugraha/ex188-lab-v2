#!/usr/bin/env bash
set -uo pipefail
LAB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${LAB_DIR}/../../lib/common.sh"
source "${LAB_DIR}/../../lib/grade.sh"

grade_init "persisting-lab"

check_cmd "Network 'persisting-net' exists with DNS enabled" \
    "persisting-net missing or DNS disabled" \
    bash -c "[[ \"\$(podman network inspect -f '{{.DNSEnabled}}' persisting-net 2>/dev/null)\" == 'true' ]]"
check_cmd "Named volume 'postgres-vol' contains imported PG_VERSION" \
    "postgres-vol missing or empty" \
    bash -c "mp=\$(podman volume inspect -f '{{.Mountpoint}}' postgres-vol 2>/dev/null) && find \"\${mp}\" -name PG_VERSION | grep -q ."
assert_container_running "persisting-db" "Container 'persisting-db' is running"
assert_container_running "persisting-backend" "Container 'persisting-backend' is running"
assert_container_env "persisting-backend" "DB_HOST=persisting-db" "persisting-backend has DB_HOST=persisting-db"
assert_container_port "persisting-backend" "8080" "8080" "Port 8080->8080 published on persisting-backend"
assert_container_running "persisting-frontend" "Container 'persisting-frontend' is running"
assert_container_port "persisting-frontend" "3000" "8080" "Port 3000->8080 published on persisting-frontend"
assert_http_ok "http://127.0.0.1:8080/api/shorturl/a9yi4rcl5uuzunv" "developers\.redhat\.com" \
    "Backend returns seeded shorturl a9yi4rcl5uuzunv"
assert_http_ok "http://127.0.0.1:3000/api/shorturl/a9yi4rcl5uuzunv" "developers\.redhat\.com" \
    "Frontend proxies /api/shorturl/a9yi4rcl5uuzunv on :3000"

grade_finish
