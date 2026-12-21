# Lab: EX188 Timed Exam Simulation (Bunker Stack)

## Outcomes
Simulate a full EX188 exam under realistic constraints (no hints needed once mastered!):
1. **Build & Push with Build Secret:** Build a two-stage Go API image from `/home/student/DO188/labs/exam-mock-bunker/api/`, mounting build secret `build_key` (`build-key.txt`) during `RUN` to write its SHA-256 hex digest to `/etc/build-digest` without leaking the raw key, and push to `registry.ocp4.example.com:8443/developer/bunker-api:1.0` (`developer:developer`).
2. **Podman Kube Play + Memory Limit:** Deploy `/home/student/DO188/labs/exam-mock-bunker/bunker-pod.yaml` (`kind: Pod`, name `bunker-pod`) via `podman kube play` containing:
   - `redis` (`docker.io/library/redis:7-alpine`)
   - `api` (`registry.ocp4.example.com:8443/developer/bunker-api:1.0`) with `hostPort: 8095 -> containerPort: 8080`, `REDIS_HOST=127.0.0.1`, and `resources.limits.memory: 128Mi`.
3. **Quadlet Systemd Service:** Create `~/.config/containers/systemd/bunker-static.container` running `registry.access.redhat.com/ubi10/httpd-24:latest` (`ContainerName=bunker-static`), publishing `8096:8080`, mounting `/home/student/DO188/labs/exam-mock-bunker/public:/var/www/html:Z`, and running via `systemctl --user start bunker-static.service` (with `linger` enabled).

## Finish
```bash
cd ~ && do188 finish exam-mock-bunker
```
