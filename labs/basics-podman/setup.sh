#!/usr/bin/env bash
set -euo pipefail
LAB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${LAB_DIR}/../../lib/common.sh"

WORK="$(do188_labs_dir)/basics-podman"
SOL="$(do188_solutions_dir)/basics-podman"

bash "${LAB_DIR}/reset.sh" >/dev/null 2>&1 || true
mkdir -p "${WORK}" "${SOL}/secret-container"

cat > "${WORK}/index.html" <<'EOF'
<!DOCTYPE html>
<html>
<head><title>DO188 Podman Basics</title></head>
<body><h1>DO188_BASICS_PODMAN_OK</h1></body>
</html>
EOF

cat > "${SOL}/secret-container/Containerfile" <<'EOF'
FROM registry.access.redhat.com/ubi10/ubi-minimal:latest
RUN echo "DO188_SECRET_4920_VERIFIED" > /etc/secret-file
CMD ["sleep", "3600"]
EOF

podman build -q -t localhost/basics-podman-secret:1.0 "${SOL}/secret-container" >/dev/null
podman run -d --name basics-podman-secret localhost/basics-podman-secret:1.0 >/dev/null
