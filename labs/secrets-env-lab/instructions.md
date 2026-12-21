# Lab: Podman Secrets & Environment Injection

## Outcomes
- Create Podman secrets without trailing newlines (`printf '...' | podman secret create ... -`).
- Mount secrets as files (`target=/run/secrets/...`) and as runtime environment variables (`type=env,target=...`).
- Verify secret values never appear in `podman inspect` (`Config.Env`).

## Instructions
1. Create two Podman secrets (no trailing newline):
   - `do188_api_tok` containing `SecTok_DO188_7741`
   - `do188_db_pass` containing `DbPass_DO188_9912`
2. Start PostgreSQL container `sec-db`:
   - Image: `quay.io/sclorg/postgresql-16-c10s:latest`
   - Network: `sec-net` (create this DNS-enabled network first)
   - Inject `POSTGRESQL_USER=appuser`, `POSTGRESQL_DATABASE=appdb` via `/home/student/DO188/labs/secrets-env-lab/db.env` (`--env-file`)
   - Inject `POSTGRESQL_PASSWORD` from secret `do188_db_pass` using `--secret do188_db_pass,type=env,target=POSTGRESQL_PASSWORD`.
3. Start API container `sec-api`:
   - Image: `localhost/sec-api-v2:1.0` (pre-built by setup)
   - Network: `sec-net`, Port: `8092:3000`
   - Env: `AUTH_REQUIRED=true`, `DB_HOST=sec-db`
   - Mount `do188_api_tok` at `/run/secrets/api_token` (`--secret do188_api_tok,target=/run/secrets/api_token`).
4. Verify:
   - Neither `SecTok_DO188_7741` nor `DbPass_DO188_9912` appears in `podman inspect sec-api sec-db`.
   - `curl -i -X POST -H "X-API-Token: SecTok_DO188_7741" http://127.0.0.1:8092/api/audit` returns `201`.

## Finish
```bash
cd ~ && do188 finish secrets-env-lab
```
