#!/usr/bin/env bash
set -euo pipefail
LAB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${LAB_DIR}/../../lib/common.sh"

WORK="$(do188_labs_dir)/compose-lab"
SOL="$(do188_solutions_dir)/compose-lab"

bash "${LAB_DIR}/reset.sh" >/dev/null 2>&1 || true
mkdir -p "${WORK}/wiremock/stubs/mappings" "${WORK}/wiremock/stubs/__files" \
         "${SOL}/wiremock" "${SOL}/api" "${SOL}/ui"

cat > "${WORK}/wiremock/stubs/mappings/quote.json" <<'EOF'
{
  "request": { "method": "GET", "url": "/quote" },
  "response": { "status": 200, "bodyFileName": "quote.json" }
}
EOF

cat > "${WORK}/wiremock/stubs/__files/quote.json" <<'EOF'
{"source":"wiremock-stub","quote":"Compose isolates backend-net from frontend-net!"}
EOF

cat > "${SOL}/wiremock/server.js" <<'EOF'
const http = require('http');
const fs = require('fs');
const path = require('path');

http.createServer((req, res) => {
  const mapFile = '/home/wiremock/mappings/quote.json';
  const bodyFile = '/home/wiremock/__files/quote.json';
  if (req.url === '/quote' && fs.existsSync(mapFile) && fs.existsSync(bodyFile)) {
    res.writeHead(200, { 'Content-Type': 'application/json' });
    return res.end(fs.readFileSync(bodyFile, 'utf8'));
  }
  res.writeHead(404, { 'Content-Type': 'application/json' });
  res.end(JSON.stringify({ error: 'stub not mounted at /home/wiremock' }));
}).listen(8080, '0.0.0.0');
EOF

cat > "${SOL}/wiremock/Containerfile" <<'EOF'
FROM registry.access.redhat.com/ubi10/ubi:latest
RUN dnf install -y nodejs && dnf clean all
COPY server.js /app/server.js
USER 1001
EXPOSE 8080
CMD ["node", "/app/server.js"]
EOF
podman build -q -t localhost/mock-wiremock:1.0 "${SOL}/wiremock" >/dev/null

cat > "${SOL}/api/server.js" <<'EOF'
const http = require('http');
const QUOTES_SERVICE = process.env.QUOTES_SERVICE || '';

http.createServer((req, res) => {
  if (!QUOTES_SERVICE) {
    res.writeHead(500, { 'Content-Type': 'application/json' });
    return res.end(JSON.stringify({ error: 'QUOTES_SERVICE not set' }));
  }
  http.get(`${QUOTES_SERVICE}/quote`, (upstream) => {
    let data = '';
    upstream.on('data', (c) => data += c);
    upstream.on('end', () => {
      res.writeHead(upstream.statusCode || 200, { 'Content-Type': 'application/json' });
      res.end(data);
    });
  }).on('error', (e) => {
    res.writeHead(502, { 'Content-Type': 'application/json' });
    res.end(JSON.stringify({ error: e.message }));
  });
}).listen(8080, '0.0.0.0');
EOF

cat > "${SOL}/api/Containerfile" <<'EOF'
FROM registry.access.redhat.com/ubi10/ubi:latest
RUN dnf install -y nodejs && dnf clean all
COPY server.js /app/server.js
USER 1001
EXPOSE 8080
CMD ["node", "/app/server.js"]
EOF
podman build -q -t localhost/podman-quotesapi-compose:1.0 "${SOL}/api" >/dev/null

cat > "${SOL}/ui/nginx.conf" <<'EOF'
pid /tmp/nginx.pid;
worker_processes 1;
events { worker_connections 1024; }
http {
  server {
    listen 8080;
    location /api/quotes {
      proxy_pass http://quotes-api:8080/;
    }
    location / {
      return 200 "Quotes Compose UI OK\n";
    }
  }
}
EOF

cat > "${SOL}/ui/Containerfile" <<'EOF'
FROM quay.io/nginx/nginx-unprivileged:1.26-alpine
COPY nginx.conf /etc/nginx/nginx.conf
EXPOSE 8080
EOF
podman build -q -t localhost/podman-quotes-ui:1.0 "${SOL}/ui" >/dev/null

cat > "${WORK}/compose.yaml" <<'EOF'
name: compose-lab

services:
  quotes-provider:
    image: localhost/mock-wiremock:1.0
    container_name: quotes-provider
    # TODO: mount ./wiremock/stubs:/home/wiremock:Z and attach backend-net

  quotes-api:
    image: localhost/podman-quotesapi-compose:1.0
    container_name: quotes-api
    # TODO: set QUOTES_SERVICE=http://quotes-provider:8080 and attach backend-net + frontend-net

  quotes-ui:
    image: localhost/podman-quotes-ui:1.0
    container_name: quotes-ui
    # TODO: publish 3000:8080 and attach frontend-net

networks:
  backend-net:
  frontend-net:
EOF
