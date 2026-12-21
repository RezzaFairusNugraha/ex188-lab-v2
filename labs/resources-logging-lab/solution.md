## Solution
```bash
W=/home/student/DO188/labs/resources-logging-lab

podman run -d --name limited-worker \
  --memory 256m --memory-swap 256m --cpus 0.5 --pids-limit 64 \
  registry.access.redhat.com/ubi10/ubi-minimal:latest \
  sh -c 'echo "STDOUT_READY"; echo "STDERR_WARN_01" >&2; sleep 3600'

sleep 1
podman logs -t limited-worker > "${W}/combined-ts.log" 2>&1
podman logs limited-worker >/dev/null 2> "${W}/stderr-only.log"

podman run --rm --name event-target \
  registry.access.redhat.com/ubi10/ubi-minimal:latest echo event-ok

podman events --since 15m --stream=false \
  --filter type=container \
  --filter container=event-target \
  --filter event=start \
  --filter event=die \
  --format '{{.Status}} {{.Name}}' > "${W}/events.log"
```
