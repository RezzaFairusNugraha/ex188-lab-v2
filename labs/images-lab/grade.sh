#!/usr/bin/env bash
set -uo pipefail
LAB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${LAB_DIR}/../../lib/common.sh"
source "${LAB_DIR}/../../lib/registry.sh"
source "${LAB_DIR}/../../lib/grade.sh"

grade_init "images-lab"

assert_image_exists "${REG_HOST}/developer/images-lab:latest" \
    "Image ${REG_HOST}/developer/images-lab:latest exists locally"
assert_image_exists "${REG_HOST}/developer/images-lab:grue" \
    "Image ${REG_HOST}/developer/images-lab:grue exists locally"
check_cmd "Registry ${REG_HOST} holds developer/images-lab:latest" \
    "tag 'latest' not pushed to ${REG_HOST}/developer/images-lab" \
    bash -c "curl -fsSk -u developer:developer https://${REG_HOST}/v2/developer/images-lab/tags/list | grep -q '\"latest\"'"
check_cmd "Registry ${REG_HOST} holds developer/images-lab:grue" \
    "tag 'grue' not pushed to ${REG_HOST}/developer/images-lab" \
    bash -c "curl -fsSk -u developer:developer https://${REG_HOST}/v2/developer/images-lab/tags/list | grep -q '\"grue\"'"
assert_container_running "images-lab" "Container 'images-lab' is running"
assert_container_port "images-lab" "8080" "8080" "Port 8080->8080 published on images-lab"
assert_http_ok "http://127.0.0.1:8080/" "DO188_IMAGES_LAB_GRUE_OK" \
    "http://localhost:8080 serves DO188_IMAGES_LAB_GRUE_OK"

grade_finish
