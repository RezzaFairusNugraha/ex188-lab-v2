#!/usr/bin/env bash
set -uo pipefail
LAB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${LAB_DIR}/../../lib/common.sh"

podman rm -f custom-lab >/dev/null 2>&1 || true
podman rmi -f localhost/podman-qr-app localhost/podman-certificate-generator:1.0 >/dev/null 2>&1 || true
rm -rf "$(do188_labs_dir)/custom-lab" "$(do188_solutions_dir)/custom-lab"
