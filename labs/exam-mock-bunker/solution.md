## Solution
```bash
W=/home/student/DO188/labs/exam-mock-bunker
cd "${W}/api"

cat > Containerfile <<'EOF'
FROM docker.io/library/golang:1.22 AS builder
WORKDIR /src
COPY go.mod main.go ./
RUN CGO_ENABLED=0 GOOS=linux go build -o /out/bunker-api .

FROM registry.access.redhat.com/ubi10/ubi-minimal:latest
RUN --mount=type=secret,id=build_key \
    sha256sum /run/secrets/build_key | awk '{print $1}' > /etc/build-digest
COPY --from=builder --chmod=0755 /out/bunker-api /usr/local/bin/bunker-api
USER 1001
EXPOSE 8080
CMD ["/usr/local/bin/bunker-api"]
EOF

podman login -u developer -p developer registry.ocp4.example.com:8443
podman build --secret id=build_key,src=build-key.txt \
  -t registry.ocp4.example.com:8443/developer/bunker-api:1.0 .
podman push registry.ocp4.example.com:8443/developer/bunker-api:1.0

cat > "${W}/bunker-pod.yaml" <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: bunker-pod
spec:
  containers:
    - name: redis
      image: docker.io/library/redis:7-alpine
    - name: api
      image: registry.ocp4.example.com:8443/developer/bunker-api:1.0
      ports:
        - containerPort: 8080
          hostPort: 8095
      env:
        - name: REDIS_HOST
          value: 127.0.0.1
      resources:
        limits:
          memory: 128Mi
EOF
podman kube play "${W}/bunker-pod.yaml"

sudo loginctl enable-linger student
mkdir -p ~/.config/containers/systemd
cat > ~/.config/containers/systemd/bunker-static.container <<EOF
[Unit]
Description=Bunker Static Web

[Container]
Image=registry.access.redhat.com/ubi10/httpd-24:latest
ContainerName=bunker-static
PublishPort=8096:8080
Volume=${W}/public:/var/www/html:Z

[Service]
Restart=always

[Install]
WantedBy=default.target
EOF

systemctl --user daemon-reload
systemctl --user start bunker-static.service
curl -fsS http://127.0.0.1:8095/healthz
curl -fsS http://127.0.0.1:8096/
```
