#!/usr/bin/env bash
set -uo pipefail
LAB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${LAB_DIR}/../../lib/common.sh"
source "${LAB_DIR}/../../lib/grade.sh"

grade_init "basics-podman"
WORK="$(do188_labs_dir)/basics-podman"

assert_file_contains "${WORK}/solution" "DO188_SECRET_4920_VERIFIED" \
    "Copied /etc/secret-file to ${WORK}/solution"
check_cmd "Podman network 'lab-net' exists with DNS enabled" \
    "network lab-net missing or DNS disabled" \
    bash -c "[[ \"\$(podman network inspect -f '{{.DNSEnabled}}' lab-net 2>/dev/null)\" == 'true' ]]"
assert_container_running "basics-podman-server" "Container 'basics-podman-server' is running"
assert_container_port "basics-podman-server" "8080" "8080" "Port 8080->8080 published on basics-podman-server"
assert_http_ok "http://127.0.0.1:8080/" "DO188_BASICS_PODMAN_OK" \
    "basics-podman-server serves copied index.html on host :8080"
assert_container_running "basics-podman-client" "Container 'basics-podman-client' is running"
check_cmd "basics-podman-client resolves and curls http://basics-podman-server:8080" \
    "client cannot reach basics-podman-server:8080 via DNS" \
    bash -c "podman exec basics-podman-client curl -fsS http://basics-podman-server:8080 | grep -q 'DO188_BASICS_PODMAN_OK'"

grade_finish
