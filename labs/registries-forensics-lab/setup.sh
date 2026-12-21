#!/usr/bin/env bash
set -euo pipefail
LAB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${LAB_DIR}/../../lib/common.sh"
source "${LAB_DIR}/../../lib/registry.sh"

registry_start
WORK="$(do188_labs_dir)/registries-forensics-lab"
bash "${LAB_DIR}/reset.sh" >/dev/null 2>&1 || true
mkdir -p "${WORK}"

# Seed remote tags without leaving local copies
for tg in 1.0 2.0-rc1; do
    podman tag registry.access.redhat.com/ubi10/ubi-minimal:latest "localhost/tmp-sensor:${tg}"
    registry_push_image "localhost/tmp-sensor:${tg}" "catalog/sensor:${tg}"
    podman rmi "localhost/tmp-sensor:${tg}" >/dev/null 2>&1 || true
done

# Forensic A: export/import (1 flattened layer)
podman run --name tmp-for-a registry.access.redhat.com/ubi10/ubi-minimal:latest sh -c 'echo a > /etc/for_a'
podman export -o "${WORK}/a.tar" tmp-for-a
podman rm -f tmp-for-a >/dev/null
podman import "${WORK}/a.tar" localhost/forensic-a:1.0 >/dev/null
rm -f "${WORK}/a.tar"

# Forensic B: commit (-f docker -m)
podman run --name tmp-for-b registry.access.redhat.com/ubi10/ubi-minimal:latest sh -c 'echo b > /etc/for_b'
podman commit -f docker -m "live-container-hotfix" tmp-for-b localhost/forensic-b:1.0 >/dev/null
podman rm -f tmp-for-b >/dev/null
