## Solution
```bash
podman cp basics-podman-secret:/etc/secret-file /home/student/DO188/labs/basics-podman/solution
podman network create lab-net

podman run -d --name basics-podman-server \
  -p 8080:8080 \
  --network lab-net \
  registry.access.redhat.com/ubi10/httpd-24:latest

podman cp /home/student/DO188/labs/basics-podman/index.html basics-podman-server:/var/www/html/

podman run -d --name basics-podman-client \
  --network lab-net \
  registry.access.redhat.com/ubi10/ubi-minimal:latest sleep 3600

podman exec basics-podman-client curl -s http://basics-podman-server:8080
```
