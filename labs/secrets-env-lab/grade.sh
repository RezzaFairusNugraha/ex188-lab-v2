#!/usr/bin/env bash
set -uo pipefail
LAB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${LAB_DIR}/../../lib/common.sh"
source "${LAB_DIR}/../../lib/grade.sh"

grade_init "secrets-env-lab"

check_cmd "Secret do188_api_tok exists" "secret do188_api_tok missing" podman secret exists do188_api_tok
check_cmd "Secret do188_db_pass exists" "secret do188_db_pass missing" podman secret exists do188_db_pass
assert_container_running "sec-db" "Container 'sec-db' is running"
assert_container_running "sec-api" "Container 'sec-api' is running"
check_cmd "Neither secret value leaks in podman inspect" \
    "raw secret value found in podman inspect output!" \
    bash -c "! podman inspect sec-db sec-api | grep -qE 'SecTok_DO188_7741|DbPass_DO188_9912'"
check_cmd "PostgreSQL accepts appuser TCP login with injected secret" \
    "psql auth failed on sec-db" \
    podman exec -e PGPASSWORD=DbPass_DO188_9912 sec-db psql -h 127.0.0.1 -U appuser -d appdb -c "SELECT 1;"
check_cmd "POST /api/audit with X-API-Token returns 201" \
    "POST /api/audit did not return HTTP 201" \
    bash -c "[[ \"\$(curl -s -o /dev/null -w '%{http_code}' -X POST -H 'X-API-Token: SecTok_DO188_7741' http://127.0.0.1:8092/api/audit)\" == '201' ]]"

grade_finish
