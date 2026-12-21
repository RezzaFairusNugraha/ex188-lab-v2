#!/usr/bin/env bash
set -uo pipefail
LAB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${LAB_DIR}/../../lib/common.sh"

WORK="$(do188_labs_dir)/kube-lab"
[[ -f "${WORK}/quotes-pod.yaml" ]] && podman kube down "${WORK}/quotes-pod.yaml" >/dev/null 2>&1 || true
podman pod rm -f quotes-kube-pod >/dev/null 2>&1 || true
podman rmi -f localhost/kube-quotes-api:1.0 localhost/kube-quotes-ui:1.0 >/dev/null 2>&1 || true
rm -rf "${WORK}" "$(do188_solutions_dir)/kube-lab"
