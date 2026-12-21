## Level 1 — Nudge
Use lowercase `:z` for `shared/inbox` (used by 2 containers) and uppercase `:Z` for `private-data` (used by 1 container after `podman unshare chown`).

## Level 2 — Approach
1. Run `worker-shared` with `--userns=keep-id:uid=1001,gid=1001` and `:z` mounts.
2. Run `producer-shared` with `:z` on `shared/inbox`.
3. Run `podman unshare chown -R 1001:1001 .../private-data`, then run `private-writer` with `-u 1001:1001` and `:Z`.

## Level 3 — Key Commands
```bash
mkdir -p ~/DO188/labs/selinux-keepid-lab/shared/{inbox,outbox} ~/DO188/labs/selinux-keepid-lab/private-data
podman run -d --name worker-shared --userns=keep-id:uid=1001,gid=1001 \
  -v ~/DO188/labs/selinux-keepid-lab/shared/inbox:/var/spool/worker/inbox:z \
  -v ~/DO188/labs/selinux-keepid-lab/shared/outbox:/var/spool/worker/outbox:z \
  localhost/do188-worker:1.0

podman run -d --name producer-shared \
  -v ~/DO188/labs/selinux-keepid-lab/shared/inbox:/inbox:z \
  registry.access.redhat.com/ubi10/ubi-minimal:latest \
  sh -c 'echo "JOB_DO188_OK" > /inbox/task1.job && sleep 3600'

podman unshare chown -R 1001:1001 ~/DO188/labs/selinux-keepid-lab/private-data
podman run -d --name private-writer -u 1001:1001 \
  -v ~/DO188/labs/selinux-keepid-lab/private-data:/data:Z \
  registry.access.redhat.com/ubi10/ubi-minimal:latest \
  sh -c 'echo "PRIVATE_OK" > /data/secret.txt && sleep 3600'
```
