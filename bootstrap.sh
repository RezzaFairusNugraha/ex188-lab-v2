#!/usr/bin/env bash
# Bootstrap script for ex188-lab-v2 (DO188 Workstation Style on RHEL 10 + Podman)
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/lib/common.sh"
source "${SCRIPT_DIR}/lib/registry.sh"

log_header "Bootstrapping EX188 Practice Lab v2 (DO188 Workstation Style)"

PACKAGES=(podman skopeo jq httpd-tools curl openssl tar gzip python3 python3-pip)
log_info "Ensuring required packages are installed..."
run_privileged dnf install -y "${PACKAGES[@]}" >/dev/null

if ! command -v podman-compose >/dev/null 2>&1; then
    run_privileged dnf install -y podman-compose >/dev/null 2>&1 \
        || run_privileged python3 -m pip install --break-system-packages -q podman-compose >/dev/null 2>&1 \
        || log_warn "Could not install podman-compose automatically."
fi

if ! id student >/dev/null 2>&1; then
    run_privileged useradd -m -s /bin/bash student
    printf 'student:student\n' | run_privileged chpasswd
fi
if ! grep -q '^student:' /etc/subuid 2>/dev/null; then
    run_privileged usermod --add-subuids 100000-165535 --add-subgids 100000-165535 student
fi
printf 'student ALL=(ALL) NOPASSWD: ALL\n' | run_privileged tee /etc/sudoers.d/90-ex188-student >/dev/null
run_privileged chmod 0440 /etc/sudoers.d/90-ex188-student
run_privileged loginctl enable-linger student >/dev/null 2>&1 || true

INSTALL_DIR="/opt/ex188-lab-v2"
if [[ "${SCRIPT_DIR}" != "${INSTALL_DIR}" ]]; then
    log_info "Installing suite to ${INSTALL_DIR}..."
    run_privileged rm -rf "${INSTALL_DIR}"
    run_privileged mkdir -p "${INSTALL_DIR}"
    run_privileged cp -a "${SCRIPT_DIR}/." "${INSTALL_DIR}/"
fi

run_privileged chmod +x "${INSTALL_DIR}/bin/do188" "${INSTALL_DIR}/bootstrap.sh"
run_privileged find "${INSTALL_DIR}/labs" "${INSTALL_DIR}/lib" -name '*.sh' -exec chmod +x {} + 2>/dev/null || true
run_privileged ln -sf "${INSTALL_DIR}/bin/do188" /usr/local/bin/do188
run_privileged ln -sf "${INSTALL_DIR}/bin/do188" /usr/bin/do188

STUDENT_HOME="$(getent passwd student | cut -d: -f6)"
run_privileged mkdir -p "${STUDENT_HOME}/bin" "${STUDENT_HOME}/DO188/labs" "${STUDENT_HOME}/DO188/solutions" "${STUDENT_HOME}/.do188-lab"
run_privileged ln -sf "${INSTALL_DIR}/bin/do188" "${STUDENT_HOME}/bin/do188"
run_privileged chown -R student:student "${STUDENT_HOME}/bin" "${STUDENT_HOME}/DO188" "${STUDENT_HOME}/.do188-lab"

registry_start

hr
log_ok "Bootstrap complete!"
printf '\nNext steps:\n'
printf '  1. Switch to student:  %ssudo -iu student%s\n' "${C_BOLD}" "${C_RESET}"
printf '  2. List labs:          %sdo188 list%s\n' "${C_BOLD}" "${C_RESET}"
printf '  3. Start first lab:    %sdo188 start basics-podman%s\n' "${C_BOLD}" "${C_RESET}"
printf '  4. Watch live (tab 2): %sdo188 watch basics-podman%s\n' "${C_BOLD}" "${C_RESET}"
