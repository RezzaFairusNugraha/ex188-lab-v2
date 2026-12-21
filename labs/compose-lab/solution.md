## Solution
```bash
cd /home/student/DO188/labs/compose-lab

cat > compose.yaml <<'EOF'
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

podman compose up -d
curl -fsS http://localhost:3000/api/quotes
```
