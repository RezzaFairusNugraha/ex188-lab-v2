# Lab: Comprehensive Review (Beeper 3-Tier Application)

## Outcomes
Combine every EX188 skill in one end-to-end deployment:
- Custom DNS-enabled Podman networks (`beeper-backend`, `beeper-frontend`)
- Persistent PostgreSQL database with named volume (`beeper-data`)
- Multi-stage API build (`beeper-api:v1`)
- Multi-stage UI + NGINX build (`beeper-ui:v1`)
- Network isolation + end-to-end verification

## Specifications
1. Create two DNS-enabled Podman networks: `beeper-backend` and `beeper-frontend`.
2. Start PostgreSQL container `beeper-db`:
   - Image: `quay.io/sclorg/postgresql-16-c10s:latest`
   - Network: `beeper-backend`
   - Volume: `beeper-data:/var/lib/pgsql/data`
   - Environment: `POSTGRESQL_USER=beeper`, `POSTGRESQL_PASSWORD=beeper123`, `POSTGRESQL_DATABASE=beeper`
3. Build multi-stage image `beeper-api:v1` from `/home/student/DO188/labs/comprehensive-review/beeper-backend/`:
   - **Stage 1 (`docker.io/library/golang:1.22`):** compile `main.go` (`CGO_ENABLED=0`) to `/out/beeper-api`.
   - **Stage 2 (`registry.access.redhat.com/ubi10/ubi-minimal:latest`):** copy binary to `/usr/local/bin/beeper-api` (`0755`), `USER 1001`, `CMD ["/usr/local/bin/beeper-api"]`.
4. Start container `beeper-api` from `beeper-api:v1`:
   - Environment: `DB_HOST=beeper-db`
   - Connected to **both** `beeper-backend` and `beeper-frontend` (`podman network connect` for the second network!).
5. Build multi-stage image `beeper-ui:v1` from `/home/student/DO188/labs/comprehensive-review/beeper-ui/`:
   - **Stage 1 (`registry.access.redhat.com/ubi10/nodejs-20:latest`):** run `npm run build` to produce `/app/dist/index.html`.
   - **Stage 2 (`quay.io/nginx/nginx-unprivileged:1.26-alpine`):** copy `nginx.conf` to `/etc/nginx/nginx.conf` and `/app/dist` to `/usr/share/nginx/html`, `CMD ["nginx", "-g", "daemon off;"]`.
6. Start container `beeper-ui` from `beeper-ui:v1`:
   - Network: `beeper-frontend`
   - Port: `8080:8080`
7. Verify `http://localhost:8080/` and `http://localhost:8080/api/beeps` (including creating a beep via `POST /api/beeps`!).

## Finish
```bash
cd ~ && do188 finish comprehensive-review
```
