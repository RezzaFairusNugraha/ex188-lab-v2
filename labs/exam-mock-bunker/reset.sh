#!/usr/bin/env bash
set -uo pipefail
LAB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${LAB_DIR}/../../lib/common.sh"
source "${LAB_DIR}/../../lib/registry.sh"

WORK="$(do188_labs_dir)/exam-mock-bunker"
QFILE="$(student_home)/.config/containers/systemd/bunker-static.container"

systemctl --user stop bunker-static.service >/dev/null 2>&1 || true
rm -f "${QFILE}"
systemctl --user daemon-reload >/dev/null 2>&1 || true
[[ -f "${WORK}/bunker-pod.yaml" ]] && podman kube down "${WORK}/bunker-pod.yaml" >/dev/null 2>&1 || true
podman pod rm -f bunker-pod >/dev/null 2>&1 || true
podman rm -f bunker-static >/dev/null 2>&1 || true
podman rmi -f "${REG_HOST}/developer/bunker-api:1.0" >/dev/null 2>&1 || true
rm -rf "${WORK}"
