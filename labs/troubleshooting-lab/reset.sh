#!/usr/bin/env bash
set -uo pipefail
LAB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${LAB_DIR}/../../lib/common.sh"
source "${LAB_DIR}/../../lib/registry.sh"

podman rm -f quotes-ui quotes-api-v1 quotes-api-v2 >/dev/null 2>&1 || true
podman network rm -f quotes-net >/dev/null 2>&1 || true
podman rmi -f localhost/quotes-ui-versioning:1.0 localhost/quotes-v1:1.0 localhost/quotes-v2:1.0 \
  "${REG_HOST}/redhattraining/quotes-v1:1.0" "${REG_HOST}/redhattraining/quotes-v2:1.0" >/dev/null 2>&1 || true
rm -rf "$(do188_labs_dir)/troubleshooting-lab" "$(do188_solutions_dir)/troubleshooting-lab"
