## Level 1 — Nudge
Fill in the `# TODO:` lines in `~/DO188/labs/custom-lab/Containerfile` using `RUN`, `ENV`, `COPY --from=certgen`, `WORKDIR`, `USER`, and `ENTRYPOINT`.

## Level 2 — Approach
Run `./gen_certificates.sh` in Stage 1, copy `/certs` to `/etc/pki/tls/private/certs` in Stage 2, set `WORKDIR /app`, run `npm install --omit=dev`, switch to `USER student`, and set `ENTRYPOINT ["npm", "start"]`.

## Level 3 — Key Commands
```bash
cat > ~/DO188/labs/custom-lab/Containerfile <<'EOF'
FROM localhost/podman-certificate-generator:1.0 AS certgen
RUN ./gen_certificates.sh

FROM registry.access.redhat.com/ubi10/ubi:latest
RUN dnf install -y nodejs && useradd -u 1001 -m student && dnf clean all
ENV TLS_PORT=8443 HTTP_PORT=8080 CERTS_PATH=/etc/pki/tls/private/certs
COPY --from=certgen /certs /etc/pki/tls/private/certs
WORKDIR /app
COPY --chown=student:student package.json index.js ./
RUN npm install --omit=dev
USER student
ENTRYPOINT ["npm", "start"]
EOF
podman build -t localhost/podman-qr-app ~/DO188/labs/custom-lab
podman run -d --name custom-lab -p 8080:8080 -p 9443:8443 localhost/podman-qr-app
```
