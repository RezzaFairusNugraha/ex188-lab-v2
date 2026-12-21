# Lab: Persisting Data

## Outcomes
- Create named Podman volumes and import data from a `.tar.gz` archive (`podman volume import`).
- Wire a 3-tier application (PostgreSQL database + backend API + NGINX frontend) on a custom Podman network (`persisting-net`).

## Instructions
`do188 start persisting-lab` stages `postgres-vol.tar.gz` in `/home/student/DO188/labs/persisting-lab/` and pre-builds `localhost/podman-urlshortener-backend:1.0` and `localhost/podman-urlshortener-frontend:1.0`.

1. Create a Podman network named `persisting-net` (DNS enabled).
2. Create a named volume `postgres-vol` and import `/home/student/DO188/labs/persisting-lab/postgres-vol.tar.gz` into it (`podman volume import`).
3. Start the PostgreSQL database container:
   - Name: `persisting-db`
   - Image: `quay.io/sclorg/postgresql-16-c10s:latest`
   - Network: `persisting-net`
   - Environment: `POSTGRESQL_USER=user`, `POSTGRESQL_PASSWORD=pass`, `POSTGRESQL_DATABASE=db`
   - Volume: `postgres-vol:/var/lib/pgsql/data`
4. Start the backend API container:
   - Name: `persisting-backend`
   - Image: `localhost/podman-urlshortener-backend:1.0`
   - Network: `persisting-net`
   - Environment: `DB_HOST=persisting-db`
   - Port: `8080:8080`
5. Start the frontend NGINX proxy container:
   - Name: `persisting-frontend`
   - Image: `localhost/podman-urlshortener-frontend:1.0`
   - Network: `persisting-net`
   - Port: `3000:8080`
6. Verify both `http://localhost:3000/` and `http://localhost:8080/api/shorturl/a9yi4rcl5uuzunv` work!

## Finish
```bash
cd ~ && do188 finish persisting-lab
```
