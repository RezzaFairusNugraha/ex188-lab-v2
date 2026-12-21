#!/usr/bin/env bash
set -uo pipefail
LAB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${LAB_DIR}/../../lib/common.sh"

WORK="$(do188_labs_dir)/selinux-keepid-lab"
podman rm -f worker-shared producer-shared private-writer >/dev/null 2>&1 || true
podman rmi -f localhost/do188-worker:1.0 >/dev/null 2>&1 || true
if [[ -d "${WORK}" ]]; then
    podman unshare rm -rf "${WORK}" >/dev/null 2>&1 || rm -rf "${WORK}"
fi
rm -rf "$(do188_solutions_dir)/selinux-keepid-lab"
