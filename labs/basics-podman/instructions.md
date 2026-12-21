# Lab: Podman Basics

## Outcomes
- Manage local containers.
- Copy files in and out of containers.
- Run application containers connected via a Podman network (`lab-net`).
- Forward a port from a container to the host machine (`8080:8080`).

## Instructions
1. `do188 start basics-podman` started the `basics-podman-secret` container containing `/etc/secret-file`.
   Copy `/etc/secret-file` from `basics-podman-secret` to `/home/student/DO188/labs/basics-podman/solution`.
2. Create a DNS-enabled Podman network named `lab-net`.
3. Start a detached container named `basics-podman-server`:
   - Image: `registry.access.redhat.com/ubi10/httpd-24:latest`
   - Ports: `8080:8080`
   - Network: `lab-net`
4. Copy `/home/student/DO188/labs/basics-podman/index.html` into `/var/www/html/` inside `basics-podman-server`.
5. Start a detached client container named `basics-podman-client`:
   - Image: `registry.access.redhat.com/ubi10/ubi-minimal:latest`
   - Network: `lab-net`
   - Command: `sleep 3600`
6. Confirm `basics-podman-client` can reach `basics-podman-server` by DNS name on port `8080`:
   `podman exec basics-podman-client curl -s http://basics-podman-server:8080`

## Finish
```bash
cd ~ && do188 finish basics-podman
```
