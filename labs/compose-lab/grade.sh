#!/usr/bin/env bash
set -uo pipefail
LAB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${LAB_DIR}/../../lib/common.sh"
source "${LAB_DIR}/../../lib/grade.sh"

grade_init "compose-lab"
WORK="$(do188_labs_dir)/compose-lab"

assert_file_contains "${WORK}/compose.yaml" "^name:\s*compose-lab$" "compose.yaml preserves name: compose-lab"
assert_container_running "quotes-provider" "Container 'quotes-provider' is running"
assert_container_running "quotes-api" "Container 'quotes-api' is running"
assert_container_running "quotes-ui" "Container 'quotes-ui' is running"
assert_container_env "quotes-api" "QUOTES_SERVICE=http://quotes-provider:8080" \
    "quotes-api configures QUOTES_SERVICE=http://quotes-provider:8080"
assert_container_port "quotes-ui" "3000" "8080" "quotes-ui publishes 3000->8080"
check_cmd "quotes-provider is isolated from frontend-net" \
    "quotes-provider should NOT be on frontend-net" \
    bash -c "! podman inspect -f '{{range \$k,\$v := .NetworkSettings.Networks}}{{println \$k}}{{end}}' quotes-provider | grep -q 'frontend-net'"
assert_http_ok "http://127.0.0.1:3000/api/quotes" "wiremock-stub" \
    "http://localhost:3000/api/quotes returns mocked response end-to-end"

grade_finish
