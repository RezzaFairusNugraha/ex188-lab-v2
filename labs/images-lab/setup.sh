#!/usr/bin/env bash
set -euo pipefail
LAB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${LAB_DIR}/../../lib/common.sh"
source "${LAB_DIR}/../../lib/registry.sh"

registry_start
WORK="$(do188_labs_dir)/images-lab"
bash "${LAB_DIR}/reset.sh" >/dev/null 2>&1 || true
mkdir -p "${WORK}"

cat > "${WORK}/index.html" <<'EOF'
<!DOCTYPE html>
<html>
<head><title>DO188 Images Lab</title></head>
<body><h1>DO188_IMAGES_LAB_GRUE_OK</h1></body>
</html>
EOF

cat > "${WORK}/Containerfile" <<'EOF'
FROM registry.access.redhat.com/ubi10/httpd-24:latest
COPY index.html /var/www/html/index.html
EXPOSE 8080
EOF
