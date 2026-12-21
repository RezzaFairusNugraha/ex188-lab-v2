## Level 1 — Nudge
Login with `podman login -u developer -p developer registry.ocp4.example.com:8443`.

## Level 2 — Approach
Build directly with `-t registry.ocp4.example.com:8443/developer/images-lab`, push `:latest`, run `podman tag ...:latest ...:grue`, push `:grue`, then run `images-lab` on `-p 8080:8080`.

## Level 3 — Key Commands
```bash
cd ~/DO188/labs/images-lab
podman login -u developer -p developer registry.ocp4.example.com:8443
podman build -t registry.ocp4.example.com:8443/developer/images-lab .
podman push registry.ocp4.example.com:8443/developer/images-lab
podman tag registry.ocp4.example.com:8443/developer/images-lab:latest registry.ocp4.example.com:8443/developer/images-lab:grue
podman push registry.ocp4.example.com:8443/developer/images-lab:grue
podman run -d --name images-lab -p 8080:8080 registry.ocp4.example.com:8443/developer/images-lab:grue
```
