#!/usr/bin/env bash
set -uo pipefail
LAB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${LAB_DIR}/../../lib/common.sh"
source "${LAB_DIR}/../../lib/registry.sh"

podman rm -f tmp-for-a tmp-for-b >/dev/null 2>&1 || true
podman rmi -f localhost/forensic-a:1.0 localhost/forensic-b:1.0 \
  "${REG_HOST}/catalog/sensor:1.0" "${REG_HOST}/catalog/sensor:2.0-rc1" >/dev/null 2>&1 || true
rm -f "$(student_home)/.config/containers/registries.conf"
rm -rf "$(do188_labs_dir)/registries-forensics-lab"
