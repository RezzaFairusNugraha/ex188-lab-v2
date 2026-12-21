#!/usr/bin/env bash
set -uo pipefail
LAB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${LAB_DIR}/../../lib/common.sh"
source "${LAB_DIR}/../../lib/grade.sh"

grade_init "troubleshooting-lab"

assert_container_running "quotes-api-v1" "Container 'quotes-api-v1' is running"
assert_container_running "quotes-api-v2" "Container 'quotes-api-v2' is running"
assert_container_running "quotes-ui" "Container 'quotes-ui' is running"
assert_container_env "quotes-ui" "QUOTES_API_VERSION=v2" "quotes-ui has QUOTES_API_VERSION=v2"
assert_container_port "quotes-ui" "3000" "8080" "Port 3000->8080 published on quotes-ui"
assert_http_ok "http://127.0.0.1:3000/api/v1/quotes" '"version":"v1"' \
    "NGINX routes /api/v1/quotes to quotes-api-v1:8080"
assert_http_ok "http://127.0.0.1:3000/api/v2/quotes" '"version":"v2"' \
    "NGINX routes /api/v2/quotes to quotes-api-v2:8081"

grade_finish
