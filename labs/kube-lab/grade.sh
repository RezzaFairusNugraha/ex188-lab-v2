#!/usr/bin/env bash
set -uo pipefail
LAB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${LAB_DIR}/../../lib/common.sh"
source "${LAB_DIR}/../../lib/grade.sh"

grade_init "kube-lab"

check_cmd "Pod 'quotes-kube-pod' is Running" \
    "Pod quotes-kube-pod not running" \
    bash -c "[[ \"\$(podman pod inspect -f '{{.State}}' quotes-kube-pod 2>/dev/null)\" == 'Running' ]]"
assert_http_ok "http://127.0.0.1:8080/api/quote" "pod-kube-ok" \
    "http://localhost:8080/api/quote proxies to quotes-api and returns pod-kube-ok"

grade_finish
