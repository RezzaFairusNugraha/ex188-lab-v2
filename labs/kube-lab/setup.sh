#!/usr/bin/env bash
set -euo pipefail
LAB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${LAB_DIR}/../../lib/common.sh"

WORK="$(do188_labs_dir)/kube-lab"
SOL="$(do188_solutions_dir)/kube-lab"

bash "${LAB_DIR}/reset.sh" >/dev/null 2>&1 || true
mkdir -p "${WORK}" "${SOL}/api" "${SOL}/ui"

cat > "${SOL}/api/server.js" <<'EOF'
const http = require('http');
http.createServer((req, res) => {
  res.writeHead(200, { 'Content-Type': 'application/json' });
  res.end(JSON.stringify({ status: 'pod-kube-ok', quote: 'Podman kube play shares localhost across containers' }));
}).listen(8081, '0.0.0.0');
EOF
cat > "${SOL}/api/Containerfile" <<'EOF'
FROM registry.access.redhat.com/ubi10/ubi:latest
RUN dnf install -y nodejs && dnf clean all
COPY server.js /app/server.js
USER 1001
CMD ["node", "/app/server.js"]
EOF
podman build -q -t localhost/kube-quotes-api:1.0 "${SOL}/api" >/dev/null

cat > "${SOL}/ui/server.js" <<'EOF'
const http = require('http');
const API_URL = process.env.QUOTES_API_URL || '';
http.createServer((req, res) => {
  if (req.url === '/api/quote') {
    if (!API_URL) {
      res.writeHead(500);
      return res.end('QUOTES_API_URL not configured');
    }
    return http.get(API_URL, (up) => {
      let body = '';
      up.on('data', (c) => body += c);
      up.on('end', () => { res.writeHead(200, { 'Content-Type': 'application/json' }); res.end(body); });
    }).on('error', (e) => { res.writeHead(502); res.end(e.message); });
  }
  res.writeHead(200);
  res.end('Kube Quotes UI OK\n');
}).listen(8080, '0.0.0.0');
EOF
cat > "${SOL}/ui/Containerfile" <<'EOF'
FROM registry.access.redhat.com/ubi10/ubi:latest
RUN dnf install -y nodejs && dnf clean all
COPY server.js /app/server.js
USER 1001
CMD ["node", "/app/server.js"]
EOF
podman build -q -t localhost/kube-quotes-ui:1.0 "${SOL}/ui" >/dev/null

# Broken YAML: wrong QUOTES_API_URL (wrong port 9090) and wrong hostPort (missing)
cat > "${WORK}/quotes-pod.yaml" <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: quotes-kube-pod
spec:
  containers:
    - name: quotes-api
      image: localhost/kube-quotes-api:1.0
      ports:
        - containerPort: 8081
    - name: quotes-ui
      image: localhost/kube-quotes-ui:1.0
      ports:
        - containerPort: 8080
      env:
        - name: QUOTES_API_URL
          value: http://127.0.0.1:9090
EOF
