#!/usr/bin/env bash
set -uo pipefail
LAB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${LAB_DIR}/../../lib/common.sh"

podman rm -f sec-api sec-db >/dev/null 2>&1 || true
podman network rm -f sec-net >/dev/null 2>&1 || true
podman secret rm do188_api_tok do188_db_pass >/dev/null 2>&1 || true
podman rmi -f localhost/sec-api-v2:1.0 >/dev/null 2>&1 || true
rm -rf "$(do188_labs_dir)/secrets-env-lab" "$(do188_solutions_dir)/secrets-env-lab"
