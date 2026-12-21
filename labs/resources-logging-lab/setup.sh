#!/usr/bin/env bash
set -euo pipefail
LAB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${LAB_DIR}/../../lib/common.sh"

WORK="$(do188_labs_dir)/resources-logging-lab"
bash "${LAB_DIR}/reset.sh" >/dev/null 2>&1 || true
mkdir -p "${WORK}"
