#!/usr/bin/env bash
set -uo pipefail
LAB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${LAB_DIR}/../../lib/common.sh"

podman rm -f beeper-ui beeper-api beeper-db >/dev/null 2>&1 || true
podman volume rm -f beeper-data >/dev/null 2>&1 || true
podman network rm -f beeper-backend beeper-frontend >/dev/null 2>&1 || true
podman rmi -f beeper-api:v1 beeper-ui:v1 >/dev/null 2>&1 || true
rm -rf "$(do188_labs_dir)/comprehensive-review"
