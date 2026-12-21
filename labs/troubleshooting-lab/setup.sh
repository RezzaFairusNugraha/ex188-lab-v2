#!/usr/bin/env bash
set -euo pipefail
LAB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${LAB_DIR}/../../lib/common.sh"
source "${LAB_DIR}/../../lib/registry.sh"

registry_start
WORK="$(do188_labs_dir)/troubleshooting-lab"
SOL="$(do188_solutions_dir)/troubleshooting-lab"

bash "${LAB_DIR}/reset.sh" >/dev/null 2>&1 || true
mkdir -p "${WORK}" "${SOL}/v1" "${SOL}/v2" "${SOL}/ui"

cat > "${SOL}/v1/server.js" <<'EOF'
const http = require('http');
http.createServer((req, res) => {
  res.writeHead(200, { 'Content-Type': 'application/json' });
  res.end(JSON.stringify({ version: 'v1', quote: 'Containerize once, run anywhere (v1)' }));
}).listen(8080, '0.0.0.0');
EOF
cat > "${SOL}/v1/Containerfile" <<'EOF'
FROM registry.access.redhat.com/ubi10/ubi:latest
RUN dnf install -y nodejs && dnf clean all
COPY server.js /app/server.js
USER 1001
CMD ["node", "/app/server.js"]
EOF
podman build -q -t localhost/quotes-v1:1.0 "${SOL}/v1" >/dev/null
registry_push_image "localhost/quotes-v1:1.0" "redhattraining/quotes-v1:1.0"

cat > "${SOL}/v2/server.js" <<'EOF'
const http = require('http');
http.createServer((req, res) => {
  res.writeHead(200, { 'Content-Type': 'application/json' });
  res.end(JSON.stringify({ version: 'v2', quote: 'Zero-trust rootless containers on RHEL 10 (v2)' }));
}).listen(8081, '0.0.0.0');
EOF
cat > "${SOL}/v2/Containerfile" <<'EOF'
FROM registry.access.redhat.com/ubi10/ubi:latest
RUN dnf install -y nodejs && dnf clean all
COPY server.js /app/server.js
USER 1001
CMD ["node", "/app/server.js"]
EOF
podman build -q -t localhost/quotes-v2:1.0 "${SOL}/v2" >/dev/null
registry_push_image "localhost/quotes-v2:1.0" "redhattraining/quotes-v2:1.0"

# Broken nginx.conf inside image AND staged in WORK (wrong upstream port 9999 for v2)
cat > "${WORK}/nginx.conf" <<'EOF'
pid /tmp/nginx.pid;
worker_processes 1;
events { worker_connections 1024; }
http {
  server {
    listen 8080;
    location /api/v1/quotes {
      proxy_pass http://quotes-api-v1:8080/api/v1/quotes;
    }
    location /api/v2/quotes {
      proxy_pass http://quotes-api-v2:9999/api/v2/quotes;
    }
    location / {
      return 200 "Quotes UI ready (QUOTES_API_VERSION configured)\n";
    }
  }
}
EOF

cp "${WORK}/nginx.conf" "${SOL}/ui/nginx.conf"
cat > "${SOL}/ui/Containerfile" <<'EOF'
FROM quay.io/nginx/nginx-unprivileged:1.26-alpine
COPY nginx.conf /etc/nginx/nginx.conf
EXPOSE 8080
EOF
podman build -q -t localhost/quotes-ui-versioning:1.0 "${SOL}/ui" >/dev/null

# Plant broken state:
# 1) quotes-api-v1 running on default bridge (no DNS)
# 2) quotes-api-v2 missing (not pulled/started)
# 3) quotes-ui missing QUOTES_API_VERSION=v2 and crashing/failing DNS on default network
podman run -d --name quotes-api-v1 localhost/quotes-v1:1.0 >/dev/null
podman run -d --name quotes-ui -p 3000:8080 localhost/quotes-ui-versioning:1.0 >/dev/null 2>&1 || true
podman rmi -f localhost/quotes-v1:1.0 localhost/quotes-v2:1.0 >/dev/null 2>&1 || true
