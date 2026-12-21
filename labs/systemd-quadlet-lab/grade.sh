#!/usr/bin/env bash
set -uo pipefail
LAB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${LAB_DIR}/../../lib/common.sh"
source "${LAB_DIR}/../../lib/grade.sh"

grade_init "systemd-quadlet-lab"
QDIR="$(student_home)/.config/containers/systemd"

check_cmd "Linger enabled for student" "linger is not enabled (run sudo loginctl enable-linger student)" \
    bash -c "[[ \"\$(loginctl show-user student -p Linger --value 2>/dev/null)\" == 'yes' ]]"
assert_file_exists "${QDIR}/quadweb-data.volume" "Quadlet volume unit quadweb-data.volume exists"
assert_file_exists "${QDIR}/quadweb.container" "Quadlet container unit quadweb.container exists"
check_cmd "systemd --user quadweb.service is active" "quadweb.service is not active" \
    systemctl --user is-active --quiet quadweb.service
assert_container_running "quadweb" "Container 'quadweb' is running"
assert_container_port "quadweb" "8091" "8080" "Port 8091->8080 published on quadweb"
assert_http_ok "http://127.0.0.1:8091/" "DO188_QUADLET_OK" "http://127.0.0.1:8091/ serves DO188_QUADLET_OK"

grade_finish
