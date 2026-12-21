## Level 1 — Nudge
Create `postgres-vol` first, then run `gunzip -c postgres-vol.tar.gz | podman volume import postgres-vol -` (or `podman volume import postgres-vol postgres-vol.tar.gz` if uncompressed).

## Level 2 — Approach
Create `persisting-net`, import `postgres-vol`, then start `persisting-db`, `persisting-backend`, and `persisting-frontend` in order on `persisting-net`.

## Level 3 — Key Commands
```bash
podman network create persisting-net
podman volume create postgres-vol
gunzip -c ~/DO188/labs/persisting-lab/postgres-vol.tar.gz | podman volume import postgres-vol -

podman run -d --name persisting-db --network persisting-net \
  -e POSTGRESQL_USER=user -e POSTGRESQL_PASSWORD=pass -e POSTGRESQL_DATABASE=db \
  -v postgres-vol:/var/lib/pgsql/data \
  quay.io/sclorg/postgresql-16-c10s:latest

podman run -d --name persisting-backend --network persisting-net \
  -e DB_HOST=persisting-db -p 8080:8080 \
  localhost/podman-urlshortener-backend:1.0

podman run -d --name persisting-frontend --network persisting-net \
  -p 3000:8080 \
  localhost/podman-urlshortener-frontend:1.0
```
