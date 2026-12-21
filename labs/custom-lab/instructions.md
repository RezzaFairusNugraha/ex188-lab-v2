# Lab: Custom Container Images

## Outcomes
- Understand multistage builds.
- Run commands within a container (`RUN`).
- Set environment variables (`ENV`), working directory (`WORKDIR`), user (`USER`), and `ENTRYPOINT`.

## Instructions
`do188 start custom-lab` stages a Node.js QR-code/text app in `/home/student/DO188/labs/custom-lab` along with a starter `Containerfile` and a pre-built cert-generator image `localhost/podman-certificate-generator:1.0` containing `./gen_certificates.sh`.

1. Change to `/home/student/DO188/labs/custom-lab` and test `npm start` on the host — verify it exits gracefully with:
   `HTTP_PORT not found. Set the env variable to proceed.`
2. Complete `/home/student/DO188/labs/custom-lab/Containerfile`:
   - **Stage 1 (`builder`):** From `localhost/podman-certificate-generator:1.0`, run `./gen_certificates.sh` (which generates `server.crt` and `server.key` in `/certs`).
   - **Stage 2 (final):** From `registry.access.redhat.com/ubi10/ubi:latest` (with `nodejs` + `student` user UID `1001` already prepared in the template):
     - Set environment variables:
       - `TLS_PORT=8443`
       - `HTTP_PORT=8080`
       - `CERTS_PATH=/etc/pki/tls/private/certs`
     - Copy generated certificates from Stage 1 into `/etc/pki/tls/private/certs` (readable by `student` / `1001`).
     - Set `WORKDIR /app`.
     - Copy `package.json` and `index.js` into `/app` and run `npm install --omit=dev`.
     - Set `USER student` (or `1001`).
     - Configure `ENTRYPOINT ["npm", "start"]` so runtime arguments do not override the default command.
3. Build the image as `localhost/podman-qr-app`.
4. Start detached container `custom-lab` publishing HTTP `8080:8080` and TLS `9443:8443` (using `9443` on host so `:8443` remains free for the lab registry).
5. Verify both `http://127.0.0.1:8080/healthz` and `https://127.0.0.1:9443/healthz` (`curl -k`) return `200 OK`.

## Finish
```bash
cd ~ && do188 finish custom-lab
```
