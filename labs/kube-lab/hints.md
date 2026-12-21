## Level 1 — Nudge
In `quotes-pod.yaml`, `quotes-ui` is missing `hostPort: 8080` and points `QUOTES_API_URL` to `:9090` instead of `:8081`.

## Level 2 — Approach
Add `hostPort: 8080` under `containerPort: 8080` and change `QUOTES_API_URL` to `http://127.0.0.1:8081`, then run `podman kube play ~/DO188/labs/kube-lab/quotes-pod.yaml`.

## Level 3 — Key Commands
```bash
sed -i 's/9090/8081/' ~/DO188/labs/kube-lab/quotes-pod.yaml
sed -i '/containerPort: 8080/a\          hostPort: 8080' ~/DO188/labs/kube-lab/quotes-pod.yaml
podman kube play ~/DO188/labs/kube-lab/quotes-pod.yaml
```
