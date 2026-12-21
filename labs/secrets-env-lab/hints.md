## Level 1 — Nudge
Use `printf '...' | podman secret create ... -` so there is no trailing newline, `--secret do188_db_pass,type=env,target=POSTGRESQL_PASSWORD` on `sec-db`, and `--secret do188_api_tok,target=/run/secrets/api_token` on `sec-api`.

## Level 2 — Approach
Create `sec-net`, create both secrets, start `sec-db` with `--env-file db.env` + `type=env` secret, then start `sec-api` on `sec-net` publishing `8092:3000`.

## Level 3 — Key Commands
```bash
printf 'SecTok_DO188_7741' | podman secret create do188_api_tok -
printf 'DbPass_DO188_9912' | podman secret create do188_db_pass -
podman network create sec-net

podman run -d --name sec-db --network sec-net \
  --env-file ~/DO188/labs/secrets-env-lab/db.env \
  --secret do188_db_pass,type=env,target=POSTGRESQL_PASSWORD \
  quay.io/sclorg/postgresql-16-c10s:latest

podman run -d --name sec-api --network sec-net -p 8092:3000 \
  -e AUTH_REQUIRED=true -e DB_HOST=sec-db \
  --secret do188_api_tok,target=/run/secrets/api_token \
  localhost/sec-api-v2:1.0
```
