#!/usr/bin/env bash
set -euo pipefail
LAB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${LAB_DIR}/../../lib/common.sh"

WORK="$(do188_labs_dir)/systemd-quadlet-lab"
bash "${LAB_DIR}/reset.sh" >/dev/null 2>&1 || true
mkdir -p "${WORK}"

cat > "${WORK}/index.html" <<'EOF'
<!DOCTYPE html>
<html><body><h1>DO188_QUADLET_OK</h1></body></html>
EOF
