#!/usr/bin/env bash
set -euo pipefail
LAB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${LAB_DIR}/../../lib/common.sh"

WORK="$(do188_labs_dir)/custom-lab"
SOL="$(do188_solutions_dir)/custom-lab"

bash "${LAB_DIR}/reset.sh" >/dev/null 2>&1 || true
mkdir -p "${WORK}" "${SOL}/certgen"

cat > "${SOL}/certgen/gen_certificates.sh" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
mkdir -p /certs
openssl req -x509 -newkey rsa:2048 -nodes -days 365 \
  -subj "/CN=custom-lab.local" \
  -keyout /certs/server.key \
  -out /certs/server.crt >/dev/null 2>&1
chmod 0644 /certs/server.crt /certs/server.key
EOF

cat > "${SOL}/certgen/Containerfile" <<'EOF'
FROM registry.access.redhat.com/ubi10/ubi-minimal:latest
RUN microdnf install -y openssl && microdnf clean all
WORKDIR /certgen
COPY --chmod=0755 gen_certificates.sh /certgen/gen_certificates.sh
EOF

podman build -q -t localhost/podman-certificate-generator:1.0 "${SOL}/certgen" >/dev/null

cat > "${WORK}/package.json" <<'EOF'
{
  "name": "custom-images-lab",
  "version": "1.0.0",
  "description": "DO188 Custom Container Image QR/Text HTTP+TLS App",
  "main": "index.js",
  "scripts": {
    "start": "node index.js"
  }
}
EOF

cat > "${WORK}/index.js" <<'EOF'
'use strict';
const http = require('http');
const https = require('https');
const fs = require('fs');
const path = require('path');

const HTTP_PORT = process.env.HTTP_PORT;
if (!HTTP_PORT) {
  console.error('HTTP_PORT not found. Set the env variable to proceed.');
  process.exit(1);
}
const TLS_PORT = process.env.TLS_PORT || '8443';
const CERTS_PATH = process.env.CERTS_PATH || '/etc/pki/tls/private/certs';

function handleReq(req, res) {
  const url = new URL(req.url, 'http://localhost');
  if (url.pathname === '/healthz') {
    res.writeHead(200, { 'Content-Type': 'application/json' });
    return res.end(JSON.stringify({ status: 'ok', http: HTTP_PORT, tls: TLS_PORT }));
  }
  const text = url.searchParams.get('text') || 'DO188_QR_READY';
  const svg = `<svg xmlns="http://www.w3.org/2000/svg" width="240" height="60"><rect width="100%" height="100%" fill="#111"/><text x="12" y="36" fill="#0f0" font-family="monospace" font-size="16">QR:${text}</text></svg>`;
  res.writeHead(200, { 'Content-Type': 'image/svg+xml' });
  res.end(svg);
}

http.createServer(handleReq).listen(parseInt(HTTP_PORT, 10), '0.0.0.0', () => {
  console.log(`HTTP listening on ${HTTP_PORT}`);
});

const crt = path.join(CERTS_PATH, 'server.crt');
const key = path.join(CERTS_PATH, 'server.key');
if (fs.existsSync(crt) && fs.existsSync(key)) {
  https.createServer({ cert: fs.readFileSync(crt), key: fs.readFileSync(key) }, handleReq)
    .listen(parseInt(TLS_PORT, 10), '0.0.0.0', () => {
      console.log(`HTTPS listening on ${TLS_PORT}`);
    });
}
EOF

cat > "${WORK}/Containerfile" <<'EOF'
# Stage 1: Certificate generator
FROM localhost/podman-certificate-generator:1.0 AS certgen
# TODO: Run ./gen_certificates.sh

# Stage 2: Final runtime image
FROM registry.access.redhat.com/ubi10/ubi:latest
RUN dnf install -y nodejs && useradd -u 1001 -m student && dnf clean all

# TODO: Set ENV TLS_PORT=8443 HTTP_PORT=8080 CERTS_PATH=/etc/pki/tls/private/certs
# TODO: COPY --from=certgen /certs /etc/pki/tls/private/certs
# TODO: Set WORKDIR /app
# TODO: COPY package.json index.js ./ and RUN npm install --omit=dev
# TODO: Set USER student
# TODO: Set ENTRYPOINT ["npm", "start"]
EOF
