## Level 1 — Nudge
Break it into 3 parts: (1) Two-stage Go `Containerfile` with `--mount=type=secret,id=build_key`, (2) `bunker-pod.yaml` with `podman kube play`, (3) `bunker-static.container` in `~/.config/containers/systemd/`.

## Level 2 — Approach
Use `podman build --secret id=build_key,src=build-key.txt`, push to `registry.ocp4.example.com:8443/developer/bunker-api:1.0`, deploy `bunker-pod.yaml`, and start `bunker-static.service`.

## Level 3 — Key Commands
```bash
do188 solution exam-mock-bunker
```
