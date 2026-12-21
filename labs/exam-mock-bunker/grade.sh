#!/usr/bin/env bash
set -uo pipefail
LAB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${LAB_DIR}/../../lib/common.sh"
source "${LAB_DIR}/../../lib/registry.sh"
source "${LAB_DIR}/../../lib/grade.sh"

grade_init "exam-mock-bunker"
WORK="$(do188_labs_dir)/exam-mock-bunker"
EXP_DIGEST="$(sha256sum "${WORK}/api/build-key.txt" 2>/dev/null | awk '{print $1}')"
QFILE="$(student_home)/.config/containers/systemd/bunker-static.container"

check_cmd "bunker-api:1.0 pushed to ${REG_HOST}/developer/bunker-api" \
    "bunker-api:1.0 not found in registry" \
    bash -c "curl -fsSk -u developer:developer https://${REG_HOST}/v2/developer/bunker-api/tags/list | grep -q '\"1.0\"'"
check_cmd "Raw build secret absent from bunker-api:1.0 image" \
    "BunkerBuildSecret_9944 leaked into image!" \
    bash -c "! podman history --no-trunc ${REG_HOST}/developer/bunker-api:1.0 2>/dev/null | grep -q 'BunkerBuildSecret_9944'"
check_cmd "Pod 'bunker-pod' is Running" "bunker-pod is not running" \
    bash -c "[[ \"\$(podman pod inspect -f '{{.State}}' bunker-pod 2>/dev/null)\" == 'Running' ]]"
check_cmd "bunker-pod-api enforces 128Mi (134217728 bytes) memory limit" \
    "HostConfig.Memory on bunker-pod-api != 134217728" \
    bash -c "[[ \"\$(podman inspect -f '{{.HostConfig.Memory}}' bunker-pod-api 2>/dev/null)\" == '134217728' ]]"
assert_http_ok "http://127.0.0.1:8095/healthz" "\"build_digest\":\"${EXP_DIGEST}\"" \
    "http://127.0.0.1:8095/healthz returns matching build_digest & redis_ok"
assert_file_exists "${QFILE}" "Quadlet unit bunker-static.container exists"
check_cmd "systemd --user bunker-static.service is active" "bunker-static.service is not active" \
    systemctl --user is-active --quiet bunker-static.service
assert_http_ok "http://127.0.0.1:8096/" "EX188_BUNKER_STATIC_OK" \
    "http://127.0.0.1:8096/ serves EX188_BUNKER_STATIC_OK"

grade_finish
