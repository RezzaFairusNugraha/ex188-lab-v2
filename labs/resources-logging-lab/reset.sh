#!/usr/bin/env bash
set -uo pipefail
LAB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${LAB_DIR}/../../lib/common.sh"

podman rm -f limited-worker event-target >/dev/null 2>&1 || true
rm -rf "$(do188_labs_dir)/resources-logging-lab"
