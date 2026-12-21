## Solution
```bash
cd /home/student/DO188/labs/comprehensive-review

podman network create beeper-backend
podman network create beeper-frontend
podman volume create beeper-data

podman run -d --name beeper-db \
  --network beeper-backend \
  -v beeper-data:/var/lib/pgsql/data \
  -e POSTGRESQL_USER=beeper \
  -e POSTGRESQL_PASSWORD=beeper123 \
  -e POSTGRESQL_DATABASE=beeper \
  quay.io/sclorg/postgresql-16-c10s:latest

cat > beeper-backend/Containerfile <<'EOF'
FROM docker.io/library/golang:1.22 AS builder
WORKDIR /src
COPY go.mod main.go ./
RUN CGO_ENABLED=0 GOOS=linux go build -o /out/beeper-api .

FROM registry.access.redhat.com/ubi10/ubi-minimal:latest
COPY --from=builder --chmod=0755 /out/beeper-api /usr/local/bin/beeper-api
USER 1001
EXPOSE 8080
CMD ["/usr/local/bin/beeper-api"]
EOF
podman build -t beeper-api:v1 beeper-backend

podman run -d --name beeper-api \
  --network beeper-backend \
  -e DB_HOST=beeper-db \
  beeper-api:v1
podman network connect beeper-frontend beeper-api

cat > beeper-ui/Containerfile <<'EOF'
FROM registry.access.redhat.com/ubi10/nodejs-20:latest AS builder
USER 0
WORKDIR /app
COPY package.json build.js ./
COPY src ./src
RUN npm run build

FROM quay.io/nginx/nginx-unprivileged:1.26-alpine
COPY nginx.conf /etc/nginx/nginx.conf
COPY --from=builder /app/dist /usr/share/nginx/html
EXPOSE 8080
CMD ["nginx", "-g", "daemon off;"]
EOF
podman build -t beeper-ui:v1 beeper-ui

podman run -d --name beeper-ui \
  --network beeper-frontend \
  -p 8080:8080 \
  beeper-ui:v1

curl -fsS http://localhost:8080/
curl -fsS http://localhost:8080/api/beeps
```
