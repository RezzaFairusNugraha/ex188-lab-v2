## Level 1 — Nudge
Create `beeper-backend` and `beeper-frontend`, start `beeper-db`, build `beeper-api:v1` and `beeper-ui:v1` via two-stage `Containerfile`s, and connect `beeper-api` to both networks with `podman network connect`.

## Level 2 — Approach
1. `podman network create beeper-backend && podman network create beeper-frontend`
2. Start `beeper-db` on `beeper-backend` with `beeper-data:/var/lib/pgsql/data`
3. Build `beeper-api:v1` (golang:1.22 -> ubi-minimal) & run on `beeper-backend`, then `podman network connect beeper-frontend beeper-api`
4. Build `beeper-ui:v1` (nodejs-20 -> nginx-unprivileged) & run on `beeper-frontend` with `-p 8080:8080`

## Level 3 — Key Commands
```bash
do188 solution comprehensive-review
```
