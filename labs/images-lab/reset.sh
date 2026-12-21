#!/usr/bin/env bash
set -uo pipefail
LAB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${LAB_DIR}/../../lib/common.sh"
source "${LAB_DIR}/../../lib/registry.sh"

podman rm -f images-lab >/dev/null 2>&1 || true
podman rmi -f "${REG_HOST}/developer/images-lab:latest" "${REG_HOST}/developer/images-lab:grue" >/dev/null 2>&1 || true
rm -rf "$(do188_labs_dir)/images-lab"
