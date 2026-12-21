## Level 1 — Nudge
Use `--memory 256m --memory-swap 256m --cpus 0.5 --pids-limit 64`, `> file 2>&1` vs `>/dev/null 2> file`, and `podman events --since 15m --stream=false`.

## Level 2 — Approach
Run `limited-worker` with resource flags, redirect `podman logs -t` and `>/dev/null 2>`, then run `event-target` and filter `podman events` with `--filter type=container --filter container=event-target --filter event=start --filter event=die`.

## Level 3 — Key Commands
```bash
W=~/DO188/labs/resources-logging-lab
podman run -d --name limited-worker --memory 256m --memory-swap 256m --cpus 0.5 --pids-limit 64 \
  registry.access.redhat.com/ubi10/ubi-minimal:latest \
  sh -c 'echo "STDOUT_READY"; echo "STDERR_WARN_01" >&2; sleep 3600'

podman logs -t limited-worker > "${W}/combined-ts.log" 2>&1
podman logs limited-worker >/dev/null 2> "${W}/stderr-only.log"

podman run --rm --name event-target registry.access.redhat.com/ubi10/ubi-minimal:latest echo event-ok
podman events --since 15m --stream=false \
  --filter type=container --filter container=event-target --filter event=start --filter event=die \
  --format '{{.Status}} {{.Name}}' > "${W}/events.log"
```
