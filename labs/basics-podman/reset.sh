#!/usr/bin/env bash
set -uo pipefail
LAB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${LAB_DIR}/../../lib/common.sh"

podman rm -f basics-podman-secret basics-podman-server basics-podman-client >/dev/null 2>&1 || true
podman network rm -f lab-net >/dev/null 2>&1 || true
podman rmi -f localhost/basics-podman-secret:1.0 >/dev/null 2>&1 || true
rm -rf "$(do188_labs_dir)/basics-podman" "$(do188_solutions_dir)/basics-podman"
