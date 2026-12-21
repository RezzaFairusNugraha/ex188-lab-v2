# Lab: SELinux Bind Mounts (:z vs :Z) & Rootless UID Mapping

## Outcomes
- Troubleshoot and fix SELinux `Permission denied` errors on host bind mounts (`:z` shared vs `:Z` private).
- Map rootless UID `1001` cleanly using both `--userns=keep-id:uid=1001,gid=1001` and `podman unshare chown`.

## Instructions
1. Create host directories:
   - `/home/student/DO188/labs/selinux-keepid-lab/shared/{inbox,outbox}`
   - `/home/student/DO188/labs/selinux-keepid-lab/private-data`
2. Start **`worker-shared`** (`localhost/do188-worker:1.0`, `USER 1001`):
   - Use `--userns=keep-id:uid=1001,gid=1001` so `student` keeps ownership on host.
   - Mount `shared/inbox` -> `/var/spool/worker/inbox:z` (shared `:z`!)
   - Mount `shared/outbox` -> `/var/spool/worker/outbox:z` (shared `:z`!)
3. Start **`producer-shared`** (`registry.access.redhat.com/ubi10/ubi-minimal:latest`):
   - Mount `shared/inbox` -> `/inbox:z` (shared `:z` so it does NOT lock out `worker-shared`!)
   - Command: `sh -c 'echo "JOB_DO188_OK" > /inbox/task1.job && sleep 3600'`
4. Start **`private-writer`** (`registry.access.redhat.com/ubi10/ubi-minimal:latest`, `-u 1001:1001`):
   - Shift ownership of `private-data` with `podman unshare chown -R 1001:1001 .../private-data` (do NOT use `keep-id` here!).
   - Mount `private-data` -> `/data:Z` (private `:Z`!).
   - Command: `sh -c 'echo "PRIVATE_OK" > /data/secret.txt && sleep 3600'`
5. Verify `shared/outbox/task1.done` and `private-data/secret.txt` both exist while all 3 containers stay `Running`!

## Finish
```bash
cd ~ && do188 finish selinux-keepid-lab
```
