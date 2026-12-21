## Level 1 — Nudge
Login to `registry.ocp4.example.com:8443` (`developer:developer`), create a custom network `quotes-net`, and check `nginx.conf` for port `9999` (must be `8081`!).

## Level 2 — Approach
1. Create `quotes-net` and recreate `quotes-api-v1` + `quotes-api-v2` on `quotes-net`.
2. Replace `9999` with `8081` in `~/DO188/labs/troubleshooting-lab/nginx.conf`.
3. Recreate `quotes-ui` on `quotes-net` with `-p 3000:8080`, `-e QUOTES_API_VERSION=v2`, and `-v ~/DO188/labs/troubleshooting-lab/nginx.conf:/etc/nginx/nginx.conf:Z`.

## Level 3 — Key Commands
```bash
podman login -u developer -p developer registry.ocp4.example.com:8443
podman network create quotes-net
podman rm -f quotes-api-v1 quotes-ui
podman run -d --name quotes-api-v1 --network quotes-net registry.ocp4.example.com:8443/redhattraining/quotes-v1:1.0
podman run -d --name quotes-api-v2 --network quotes-net registry.ocp4.example.com:8443/redhattraining/quotes-v2:1.0
sed -i 's/:9999/:8081/' ~/DO188/labs/troubleshooting-lab/nginx.conf
podman run -d --name quotes-ui --network quotes-net -p 3000:8080 -e QUOTES_API_VERSION=v2 \
  -v ~/DO188/labs/troubleshooting-lab/nginx.conf:/etc/nginx/nginx.conf:Z \
  localhost/quotes-ui-versioning:1.0
```
