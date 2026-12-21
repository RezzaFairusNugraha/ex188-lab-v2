#!/usr/bin/env bash
set -uo pipefail
LAB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${LAB_DIR}/../../lib/common.sh"

podman rm -f persisting-frontend persisting-backend persisting-db tmp-seed-pg >/dev/null 2>&1 || true
podman volume rm -f postgres-vol tmp-seed-pgvol >/dev/null 2>&1 || true
podman network rm -f persisting-net >/dev/null 2>&1 || true
podman rmi -f localhost/podman-urlshortener-backend:1.0 localhost/podman-urlshortener-frontend:1.0 >/dev/null 2>&1 || true
rm -rf "$(do188_labs_dir)/persisting-lab" "$(do188_solutions_dir)/persisting-lab"
