## Level 1 — Nudge
Use `podman cp` for both copying `/etc/secret-file` out and copying `index.html` into `/var/www/html/`.

## Level 2 — Approach
1. `podman cp basics-podman-secret:/etc/secret-file ~/DO188/labs/basics-podman/solution`
2. `podman network create lab-net`
3. Run `basics-podman-server` (`ubi10/httpd-24:latest`) with `-p 8080:8080 --network lab-net`
4. `podman cp ~/DO188/labs/basics-podman/index.html basics-podman-server:/var/www/html/`
5. Run `basics-podman-client` (`ubi10/ubi-minimal:latest`) on `--network lab-net` with `sleep 3600`

## Level 3 — Key Commands
```bash
podman cp basics-podman-secret:/etc/secret-file ~/DO188/labs/basics-podman/solution
podman network create lab-net
podman run -d --name basics-podman-server -p 8080:8080 --network lab-net registry.access.redhat.com/ubi10/httpd-24:latest
podman cp ~/DO188/labs/basics-podman/index.html basics-podman-server:/var/www/html/
podman run -d --name basics-podman-client --network lab-net registry.access.redhat.com/ubi10/ubi-minimal:latest sleep 3600
podman exec basics-podman-client curl -s http://basics-podman-server:8080
```
