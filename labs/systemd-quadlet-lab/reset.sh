#!/usr/bin/env bash
set -uo pipefail
LAB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${LAB_DIR}/../../lib/common.sh"

QDIR="$(student_home)/.config/containers/systemd"
systemctl --user stop quadweb.service >/dev/null 2>&1 || true
rm -f "${QDIR}/quadweb.container" "${QDIR}/quadweb-data.volume"
systemctl --user daemon-reload >/dev/null 2>&1 || true
podman rm -f quadweb >/dev/null 2>&1 || true
podman volume rm -f systemd-quadweb-data quadweb-data >/dev/null 2>&1 || true
rm -rf "$(do188_labs_dir)/systemd-quadlet-lab"
