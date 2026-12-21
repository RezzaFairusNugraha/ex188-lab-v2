## Level 1 — Nudge
Fill in `volumes:`, `environment:`, `ports:`, and `networks:` in `~/DO188/labs/compose-lab/compose.yaml`, keeping `name: compose-lab`.

## Level 2 — Approach
Put `quotes-provider` on `backend-net`, `quotes-api` on both `backend-net` and `frontend-net`, and `quotes-ui` on `frontend-net` with `3000:8080`.

## Level 3 — Key Commands
```bash
cat > ~/DO188/labs/compose-lab/compose.yaml <<'EOF'
name: compose-lab

services:
  quotes-provider:
    image: localhost/mock-wiremock:1.0
    container_name: quotes-provider
    volumes:
      - ./wiremock/stubs:/home/wiremock:Z
    networks:
      - backend-net

  quotes-api:
    image: localhost/podman-quotesapi-compose:1.0
    container_name: quotes-api
    depends_on:
      - quotes-provider
    environment:
      QUOTES_SERVICE: http://quotes-provider:8080
    networks:
      - backend-net
      - frontend-net

  quotes-ui:
    image: localhost/podman-quotes-ui:1.0
    container_name: quotes-ui
    depends_on:
      - quotes-api
    ports:
      - "3000:8080"
    networks:
      - frontend-net

networks:
  backend-net:
  frontend-net:
EOF
cd ~/DO188/labs/compose-lab && podman compose up -d
```
