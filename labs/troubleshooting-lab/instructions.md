# Lab: Troubleshooting Containers

## Outcomes
- Check container logs (`podman logs`).
- Troubleshoot container networking & DNS problems.
- Configure containers via environment variables (`QUOTES_API_VERSION=v2`).
- Override container configuration files with host bind mounts (`:Z`).

## Instructions
`do188 start troubleshooting-lab` deploys the `quotes` application in a **broken** state!

1. Ensure the following three containers are running on a DNS-enabled Podman network (e.g., `quotes-net`):
   - `quotes-api-v1` (image: `registry.ocp4.example.com:8443/redhattraining/quotes-v1:1.0`, listens on port `8080`)
   - `quotes-api-v2` (image: `registry.ocp4.example.com:8443/redhattraining/quotes-v2:1.0`, listens on port `8081`)
   - `quotes-ui` (image: `localhost/quotes-ui-versioning:1.0`, port mapping `3000:8080`, `QUOTES_API_VERSION=v2`)
   *(Note: `quotes-api-v2` was NOT started yet — authenticate to `registry.ocp4.example.com:8443` as `developer:developer` and pull/start it!)*
2. Inspect `podman logs quotes-ui` and `/home/student/DO188/labs/troubleshooting-lab/nginx.conf`:
   - Fix `quotes-ui` so it is on the **same Podman network** as `quotes-api-v1` and `quotes-api-v2`.
   - Fix `/home/student/DO188/labs/troubleshooting-lab/nginx.conf` so:
     - `/api/v1/quotes` proxies to `http://quotes-api-v1:8080/api/v1/quotes`
     - `/api/v2/quotes` proxies to `http://quotes-api-v2:8081/api/v2/quotes`
   - Bind-mount the fixed `nginx.conf` onto `/etc/nginx/nginx.conf:Z` in `quotes-ui`.
3. Verify:
   - `curl -fsS http://localhost:3000/api/v1/quotes`
   - `curl -fsS http://localhost:3000/api/v2/quotes`

## Finish
```bash
cd ~ && do188 finish troubleshooting-lab
```
