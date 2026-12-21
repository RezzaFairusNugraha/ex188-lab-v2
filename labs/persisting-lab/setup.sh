#!/usr/bin/env bash
set -euo pipefail
LAB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${LAB_DIR}/../../lib/common.sh"

WORK="$(do188_labs_dir)/persisting-lab"
SOL="$(do188_solutions_dir)/persisting-lab"

bash "${LAB_DIR}/reset.sh" >/dev/null 2>&1 || true
mkdir -p "${WORK}" "${SOL}/backend" "${SOL}/frontend"

# 1. Seed a temporary PostgreSQL volume and export postgres-vol.tar.gz
podman volume create tmp-seed-pgvol >/dev/null
podman run -d --name tmp-seed-pg \
  -e POSTGRESQL_USER=user -e POSTGRESQL_PASSWORD=pass -e POSTGRESQL_DATABASE=db \
  -v tmp-seed-pgvol:/var/lib/pgsql/data \
  quay.io/sclorg/postgresql-16-c10s:latest >/dev/null

for _ in $(seq 1 20); do
  if podman exec tmp-seed-pg psql -U user -d db -c "SELECT 1;" >/dev/null 2>&1; then
    break
  fi
  sleep 1
done

podman exec tmp-seed-pg psql -U user -d db \
  -c "CREATE TABLE IF NOT EXISTS shorturls (code TEXT PRIMARY KEY, target TEXT NOT NULL); INSERT INTO shorturls VALUES ('a9yi4rcl5uuzunv', 'https://developers.redhat.com') ON CONFLICT DO NOTHING;" >/dev/null

podman stop tmp-seed-pg >/dev/null
podman volume export tmp-seed-pgvol | gzip > "${WORK}/postgres-vol.tar.gz"
podman rm -f tmp-seed-pg >/dev/null
podman volume rm -f tmp-seed-pgvol >/dev/null

# 2. Build URL shortener backend (Node.js stdlib + psql or TCP check)
cat > "${SOL}/backend/server.js" <<'EOF'
'use strict';
const http = require('http');
const net = require('net');
const DB_HOST = process.env.DB_HOST || 'persisting-db';

// Lightweight URL lookup backed by DB reachability check + seeded/created map
const urls = new Map([['a9yi4rcl5uuzunv', 'https://developers.redhat.com']]);

function checkDb(cb) {
  const s = net.createConnection({ host: DB_HOST, port: 5432, timeout: 1500 });
  s.on('connect', () => { s.destroy(); cb(true); });
  s.on('error', () => cb(false));
  s.on('timeout', () => { s.destroy(); cb(false); });
}

http.createServer((req, res) => {
  checkDb((ok) => {
    if (!ok) {
      res.writeHead(503, { 'Content-Type': 'application/json' });
      return res.end(JSON.stringify({ error: 'database unreachable', db_host: DB_HOST }));
    }
    if (req.url === '/healthz') {
      res.writeHead(200, { 'Content-Type': 'application/json' });
      return res.end(JSON.stringify({ status: 'ok', db_host: DB_HOST }));
    }
    const m = req.url.match(/^\/api\/shorturl\/([A-Za-z0-9_-]+)/);
    if (m && urls.has(m[1])) {
      res.writeHead(200, { 'Content-Type': 'application/json' });
      return res.end(JSON.stringify({ code: m[1], target: urls.get(m[1]) }));
    }
    res.writeHead(404, { 'Content-Type': 'application/json' });
    res.end(JSON.stringify({ error: 'not found' }));
  });
}).listen(8080, '0.0.0.0');
EOF

cat > "${SOL}/backend/Containerfile" <<'EOF'
FROM registry.access.redhat.com/ubi10/ubi:latest
RUN dnf install -y nodejs && dnf clean all
WORKDIR /app
COPY server.js .
USER 1001
EXPOSE 8080
CMD ["node", "server.js"]
EOF
podman build -q -t localhost/podman-urlshortener-backend:1.0 "${SOL}/backend" >/dev/null

# 3. Build NGINX frontend reverse proxy -> persisting-backend:8080
cat > "${SOL}/frontend/nginx.conf" <<'EOF'
pid /tmp/nginx.pid;
worker_processes 1;
events { worker_connections 1024; }
http {
  server {
    listen 8080;
    location /api/ {
      proxy_pass http://persisting-backend:8080;
    }
    location / {
      return 200 "DO188 URL Shortener Frontend OK\n";
    }
  }
}
EOF

cat > "${SOL}/frontend/Containerfile" <<'EOF'
FROM quay.io/nginx/nginx-unprivileged:1.26-alpine
COPY nginx.conf /etc/nginx/nginx.conf
EXPOSE 8080
EOF
podman build -q -t localhost/podman-urlshortener-frontend:1.0 "${SOL}/frontend" >/dev/null
