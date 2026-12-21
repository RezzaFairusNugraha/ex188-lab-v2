#!/usr/bin/env bash
set -euo pipefail
LAB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${LAB_DIR}/../../lib/common.sh"

WORK="$(do188_labs_dir)/secrets-env-lab"
SOL="$(do188_solutions_dir)/secrets-env-lab"

bash "${LAB_DIR}/reset.sh" >/dev/null 2>&1 || true
mkdir -p "${WORK}" "${SOL}/api"

cat > "${WORK}/db.env" <<'EOF'
POSTGRESQL_USER=appuser
POSTGRESQL_DATABASE=appdb
EOF

cat > "${SOL}/api/server.js" <<'EOF'
const http = require('http');
const fs = require('fs');
const net = require('net');

const AUTH_REQUIRED = (process.env.AUTH_REQUIRED || 'false').toLowerCase() === 'true';
const TOKEN_FILE = process.env.API_TOKEN_FILE || '/run/secrets/api_token';
const DB_HOST = process.env.DB_HOST || 'sec-db';

function getToken() {
  return fs.existsSync(TOKEN_FILE) ? fs.readFileSync(TOKEN_FILE, 'utf8').trim() : '';
}

http.createServer((req, res) => {
  if (req.method === 'POST' && req.url === '/api/audit') {
    const tok = getToken();
    if (AUTH_REQUIRED && (!tok || req.headers['x-api-token'] !== tok)) {
      res.writeHead(401, { 'Content-Type': 'application/json' });
      return res.end(JSON.stringify({ error: 'unauthorized' }));
    }
    const s = net.createConnection({ host: DB_HOST, port: 5432, timeout: 1500 });
    s.on('connect', () => {
      s.destroy();
      res.writeHead(201, { 'Content-Type': 'application/json' });
      res.end(JSON.stringify({ status: 'created', db_reachable: true }));
    });
    s.on('error', () => {
      res.writeHead(503, { 'Content-Type': 'application/json' });
      res.end(JSON.stringify({ error: 'db unreachable' }));
    });
    return;
  }
  res.writeHead(200, { 'Content-Type': 'application/json' });
  res.end(JSON.stringify({ status: 'ok' }));
}).listen(3000, '0.0.0.0');
EOF

cat > "${SOL}/api/Containerfile" <<'EOF'
FROM registry.access.redhat.com/ubi10/ubi:latest
RUN dnf install -y nodejs && dnf clean all
COPY server.js /app/server.js
USER 1001
EXPOSE 3000
CMD ["node", "/app/server.js"]
EOF
podman build -q -t localhost/sec-api-v2:1.0 "${SOL}/api" >/dev/null
