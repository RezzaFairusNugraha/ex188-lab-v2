# Lab: Resource Limits, Logs (stdout/stderr) & podman events

## Outcomes
- Enforce container CPU, memory, swap, and PID limits.
- Separate `stdout` and `stderr` from `podman logs` with timestamps.
- Filter and format container lifecycle events (`podman events --stream=false`).

## Instructions
1. Start a detached container named `limited-worker` from `registry.access.redhat.com/ubi10/ubi-minimal:latest` running:
   `sh -c 'echo "STDOUT_READY"; echo "STDERR_WARN_01" >&2; sleep 3600'`
   with the following strict resource limits:
   - Hard RAM limit: `256m`
   - Combined RAM + swap limit: `256m`
   - CPU quota: `0.5` CPUs
   - Maximum PIDs: `64`
2. Save logs from `limited-worker` into `/home/student/DO188/labs/resources-logging-lab/`:
   - `combined-ts.log` — timestamped (`-t`) combined `stdout` + `stderr`
   - `stderr-only.log` — **only** `stderr` (`stdout` discarded)
3. Run an ephemeral/exited container named `event-target` (`registry.access.redhat.com/ubi10/ubi-minimal:latest`) running `echo event-ok`, then capture its `start` and `die` events from the last 15 minutes (`--since 15m --stream=false`) formatted as `{{.Status}} {{.Name}}` into `/home/student/DO188/labs/resources-logging-lab/events.log`.

## Finish
```bash
cd ~ && do188 finish resources-logging-lab
```
