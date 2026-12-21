#!/usr/bin/env bash
set -uo pipefail
LAB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${LAB_DIR}/../../lib/common.sh"
source "${LAB_DIR}/../../lib/grade.sh"

grade_init "custom-lab"
WORK="$(do188_labs_dir)/custom-lab"

assert_file_contains "${WORK}/Containerfile" '^\s*ENTRYPOINT\s+\["npm",\s*"start"\]' \
    "Containerfile sets exec-form ENTRYPOINT [\"npm\", \"start\"]"
assert_image_exists "localhost/podman-qr-app" "Image localhost/podman-qr-app exists"
check_cmd "Image runs as non-root user (student / 1001)" \
    "image Config.User is empty or root" \
    bash -c "u=\$(podman image inspect -f '{{.Config.User}}' localhost/podman-qr-app 2>/dev/null); [[ \"\${u}\" == 'student' || \"\${u}\" == '1001' ]]"
check_cmd "Image WORKDIR is /app" \
    "image Config.WorkingDir is not /app" \
    bash -c "[[ \"\$(podman image inspect -f '{{.Config.WorkingDir}}' localhost/podman-qr-app 2>/dev/null)\" == '/app' ]]"
assert_container_running "custom-lab" "Container 'custom-lab' is running"
assert_container_port "custom-lab" "8080" "8080" "Port 8080->8080 published on custom-lab"
assert_container_port "custom-lab" "9443" "8443" "Port 9443->8443 published on custom-lab"
assert_http_ok "http://127.0.0.1:8080/healthz" '"status":"ok"' "HTTP endpoint :8080/healthz returns 200 OK"
assert_http_ok "https://127.0.0.1:9443/healthz" '"status":"ok"' "HTTPS TLS endpoint :9443/healthz returns 200 OK"

grade_finish
