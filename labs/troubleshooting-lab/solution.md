## Solution
```bash
podman login -u developer -p developer registry.ocp4.example.com:8443
podman network create quotes-net

podman rm -f quotes-api-v1 quotes-ui
podman run -d --name quotes-api-v1 --network quotes-net \
  registry.ocp4.example.com:8443/redhattraining/quotes-v1:1.0
podman run -d --name quotes-api-v2 --network quotes-net \
  registry.ocp4.example.com:8443/redhattraining/quotes-v2:1.0

sed -i 's/:9999/:8081/' /home/student/DO188/labs/troubleshooting-lab/nginx.conf

podman run -d --name quotes-ui --network quotes-net \
  -p 3000:8080 \
  -e QUOTES_API_VERSION=v2 \
  -v /home/student/DO188/labs/troubleshooting-lab/nginx.conf:/etc/nginx/nginx.conf:Z \
  localhost/quotes-ui-versioning:1.0

curl -fsS http://localhost:3000/api/v1/quotes
curl -fsS http://localhost:3000/api/v2/quotes
```
