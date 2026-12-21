## Solution
```bash
cd /home/student/DO188/labs/custom-lab

cat > Containerfile <<'EOF'
FROM localhost/podman-certificate-generator:1.0 AS certgen
RUN ./gen_certificates.sh

FROM registry.access.redhat.com/ubi10/ubi:latest
RUN dnf install -y nodejs && useradd -u 1001 -m student && dnf clean all

ENV TLS_PORT=8443 \
    HTTP_PORT=8080 \
    CERTS_PATH=/etc/pki/tls/private/certs

COPY --from=certgen /certs /etc/pki/tls/private/certs
WORKDIR /app
COPY --chown=student:student package.json index.js ./
RUN npm install --omit=dev

USER student
ENTRYPOINT ["npm", "start"]
EOF

podman build -t localhost/podman-qr-app .
podman run -d --name custom-lab -p 8080:8080 -p 9443:8443 localhost/podman-qr-app
curl -fsS http://127.0.0.1:8080/healthz
curl -fsSk https://127.0.0.1:9443/healthz
```
