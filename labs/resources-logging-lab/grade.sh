#!/usr/bin/env bash
set -uo pipefail
LAB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${LAB_DIR}/../../lib/common.sh"
source "${LAB_DIR}/../../lib/grade.sh"

grade_init "resources-logging-lab"
WORK="$(do188_labs_dir)/resources-logging-lab"

assert_container_running "limited-worker" "Container 'limited-worker' is running"
check_cmd "limited-worker enforces 256m RAM and 256m memory-swap" \
    "Memory or MemorySwap != 268435456" \
    bash -c "[[ \"\$(podman inspect -f '{{.HostConfig.Memory}}' limited-worker 2>/dev/null)\" == '268435456' && \"\$(podman inspect -f '{{.HostConfig.MemorySwap}}' limited-worker 2>/dev/null)\" == '268435456' ]]"
check_cmd "limited-worker enforces 0.5 CPUs (CpuQuota=50000) and PidsLimit=64" \
    "CpuQuota != 50000 or PidsLimit != 64" \
    bash -c "[[ \"\$(podman inspect -f '{{.HostConfig.CpuQuota}}' limited-worker 2>/dev/null)\" == '50000' && \"\$(podman inspect -f '{{.HostConfig.PidsLimit}}' limited-worker 2>/dev/null)\" == '64' ]]"
assert_file_contains "${WORK}/combined-ts.log" "STDOUT_READY" "combined-ts.log contains STDOUT_READY"
assert_file_contains "${WORK}/combined-ts.log" "STDERR_WARN_01" "combined-ts.log contains STDERR_WARN_01"
assert_file_contains "${WORK}/stderr-only.log" "STDERR_WARN_01" "stderr-only.log contains STDERR_WARN_01"
check_cmd "stderr-only.log excludes STDOUT_READY" "stderr-only.log still contains STDOUT_READY" \
    bash -c "! grep -q 'STDOUT_READY' '${WORK}/stderr-only.log'"
assert_file_contains "${WORK}/events.log" "^start event-target$" "events.log records 'start event-target'"
assert_file_contains "${WORK}/events.log" "^(die|died) event-target$" "events.log records 'died/die event-target'"

grade_finish
