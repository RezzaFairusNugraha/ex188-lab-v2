#!/usr/bin/env bash
set -uo pipefail
LAB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${LAB_DIR}/../../lib/common.sh"
source "${LAB_DIR}/../../lib/grade.sh"

grade_init "selinux-keepid-lab"
WORK="$(do188_labs_dir)/selinux-keepid-lab"

assert_container_running "worker-shared" "Container 'worker-shared' is running"
assert_container_running "producer-shared" "Container 'producer-shared' is running"
assert_container_running "private-writer" "Container 'private-writer' is running"
assert_file_contains "${WORK}/shared/outbox/task1.done" "PROCESSED:JOB_DO188_OK" \
    "worker-shared processed task1.job into shared/outbox/task1.done"
check_cmd "producer-shared can still access /inbox (shared :z was used)" \
    "producer-shared locked out of /inbox (did you use :Z instead of :z?)" \
    podman exec producer-shared cat /inbox/task1.job
check_cmd "private-writer wrote secret.txt via podman unshare chown + :Z" \
    "private-data/secret.txt missing or unreadable" \
    bash -c "podman exec private-writer cat /data/secret.txt | grep -q 'PRIVATE_OK'"

grade_finish
