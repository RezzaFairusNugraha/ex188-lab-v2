#!/usr/bin/env bash
set -uo pipefail
LAB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${LAB_DIR}/../../lib/common.sh"

WORK="$(do188_labs_dir)/compose-lab"
[[ -f "${WORK}/compose.yaml" ]] && (cd "${WORK}" && podman-compose down -v >/dev/null 2>&1 || true)
podman rm -f quotes-ui quotes-api quotes-provider >/dev/null 2>&1 || true
podman network rm -f compose-lab_backend-net compose-lab_frontend-net >/dev/null 2>&1 || true
podman rmi -f localhost/mock-wiremock:1.0 localhost/podman-quotesapi-compose:1.0 localhost/podman-quotes-ui:1.0 >/dev/null 2>&1 || true
rm -rf "${WORK}" "$(do188_solutions_dir)/compose-lab"
