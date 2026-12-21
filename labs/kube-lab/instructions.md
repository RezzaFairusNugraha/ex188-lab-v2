# Lab: Container Orchestration with Podman Kube YAML

## Outcomes
- Debug and repair broken Kubernetes Pod YAML manifests.
- Deploy multi-container Pods using `podman kube play`.

## Instructions
`do188 start kube-lab` stages a broken Kubernetes Pod manifest at `/home/student/DO188/labs/kube-lab/quotes-pod.yaml` (your colleague made mistakes in container port, `hostPort`, and `QUOTES_API_URL`!).

1. Inspect `/home/student/DO188/labs/kube-lab/quotes-pod.yaml` and fix all errors:
   - Container `quotes-api` (`localhost/kube-quotes-api:1.0`) listens on port `8081`.
   - Container `quotes-ui` (`localhost/kube-quotes-ui:1.0`) listens on `containerPort: 8080`, must publish `hostPort: 8080`, and must set env `QUOTES_API_URL` to `http://127.0.0.1:8081` (because both containers share the Pod's `localhost`!).
2. Deploy the fixed manifest with `podman kube play /home/student/DO188/labs/kube-lab/quotes-pod.yaml`.
3. Verify `http://localhost:8080/api/quote` returns `200 OK` with `"pod-kube-ok"`.

## Finish
```bash
cd ~ && do188 finish kube-lab
```
