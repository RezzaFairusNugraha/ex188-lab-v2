#!/usr/bin/env bash
set -euo pipefail
LAB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${LAB_DIR}/../../lib/common.sh"

WORK="$(do188_labs_dir)/selinux-keepid-lab"
SOL="$(do188_solutions_dir)/selinux-keepid-lab"

bash "${LAB_DIR}/reset.sh" >/dev/null 2>&1 || true
mkdir -p "${WORK}" "${SOL}/worker"

cat > "${SOL}/worker/worker.py" <<'EOF'
import os, time
INBOX = "/var/spool/worker/inbox"
OUTBOX = "/var/spool/worker/outbox"
while True:
    for fn in os.listdir(INBOX):
        if fn.endswith(".job"):
            src = os.path.join(INBOX, fn)
            dst = os.path.join(OUTBOX, fn.replace(".job", ".done"))
            with open(src) as f:
                data = f.read().strip()
            with open(dst, "w") as f:
                f.write(f"PROCESSED:{data}\n")
    time.sleep(1)
EOF

cat > "${SOL}/worker/Containerfile" <<'EOF'
FROM registry.access.redhat.com/ubi10/ubi:latest
RUN dnf install -y python3 && mkdir -p /opt/worker /var/spool/worker/inbox /var/spool/worker/outbox && chown -R 1001:1001 /opt/worker /var/spool/worker && dnf clean all
COPY --chown=1001:1001 worker.py /opt/worker/worker.py
USER 1001
CMD ["python3", "/opt/worker/worker.py"]
EOF
podman build -q -t localhost/do188-worker:1.0 "${SOL}/worker" >/dev/null
