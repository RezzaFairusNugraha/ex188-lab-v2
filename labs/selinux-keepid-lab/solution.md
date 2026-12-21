## Solution
```bash
W=/home/student/DO188/labs/selinux-keepid-lab
mkdir -p "${W}/shared/inbox" "${W}/shared/outbox" "${W}/private-data"

podman run -d --name worker-shared --userns=keep-id:uid=1001,gid=1001 \
  -v "${W}/shared/inbox:/var/spool/worker/inbox:z" \
  -v "${W}/shared/outbox:/var/spool/worker/outbox:z" \
  localhost/do188-worker:1.0

podman run -d --name producer-shared \
  -v "${W}/shared/inbox:/inbox:z" \
  registry.access.redhat.com/ubi10/ubi-minimal:latest \
  sh -c 'echo "JOB_DO188_OK" > /inbox/task1.job && sleep 3600'

podman unshare chown -R 1001:1001 "${W}/private-data"
podman run -d --name private-writer -u 1001:1001 \
  -v "${W}/private-data:/data:Z" \
  registry.access.redhat.com/ubi10/ubi-minimal:latest \
  sh -c 'echo "PRIVATE_OK" > /data/secret.txt && sleep 3600'
```
