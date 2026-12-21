## Solution
```bash
printf 'SecTok_DO188_7741' | podman secret create do188_api_tok -
printf 'DbPass_DO188_9912' | podman secret create do188_db_pass -
podman network create sec-net

podman run -d --name sec-db --network sec-net \
  --env-file /home/student/DO188/labs/secrets-env-lab/db.env \
  --secret do188_db_pass,type=env,target=POSTGRESQL_PASSWORD \
  quay.io/sclorg/postgresql-16-c10s:latest

sleep 4

podman run -d --name sec-api --network sec-net -p 8092:3000 \
  -e AUTH_REQUIRED=true -e DB_HOST=sec-db \
  --secret do188_api_tok,target=/run/secrets/api_token \
  localhost/sec-api-v2:1.0

curl -i -X POST -H "X-API-Token: SecTok_DO188_7741" http://127.0.0.1:8092/api/audit
```
