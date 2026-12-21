#!/usr/bin/env bash
# Shared constants, ANSI colors, logging, and path helpers for ex188-lab-v2 (DO188 style).

if [[ -n "${_DO188_COMMON_LOADED:-}" ]]; then
    return 0
fi
readonly _DO188_COMMON_LOADED=1

LAB_LIB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LAB_ROOT="$(cd "${LAB_LIB_DIR}/.." && pwd)"
LAB_BIN_DIR="${LAB_ROOT}/bin"
LAB_LABS_DIR="${LAB_ROOT}/labs"
LAB_CERTS_DIR="${LAB_CERTS_DIR:-/opt/ex188-lab-v2/certs}"

export LAB_LIB_DIR LAB_ROOT LAB_BIN_DIR LAB_LABS_DIR LAB_CERTS_DIR

if [[ -z "${NO_COLOR:-}" ]] && { [[ -t 1 ]] || [[ "${LAB_FORCE_COLOR:-0}" == "1" ]]; }; then
    C_RESET=$'\033[0m'
    C_BOLD=$'\033[1m'
    C_DIM=$'\033[2m'
    C_RED=$'\033[31m'
    C_GREEN=$'\033[32m'
    C_YELLOW=$'\033[33m'
    C_BLUE=$'\033[34m'
    C_CYAN=$'\033[36m'
else
    C_RESET=""
    C_BOLD=""
    C_DIM=""
    C_RED=""
    C_GREEN=""
    C_YELLOW=""
    C_BLUE=""
    C_CYAN=""
fi

export C_RESET C_BOLD C_DIM C_RED C_YELLOW C_GREEN C_BLUE C_CYAN

hr() {
    printf '%s\n' "${C_DIM}------------------------------------------------------------------------------${C_RESET}"
}

log_header() {
    printf '\n%s%s%s\n' "${C_BOLD}${C_CYAN}" "$*" "${C_RESET}"
    hr
}

log_info() {
    printf '%s[INFO]%s %s\n' "${C_BLUE}${C_BOLD}" "${C_RESET}" "$*"
}

log_ok() {
    printf '%s[PASS]%s %s\n' "${C_GREEN}${C_BOLD}" "${C_RESET}" "$*"
}

log_warn() {
    printf '%s[WARN]%s %s\n' "${C_YELLOW}${C_BOLD}" "${C_RESET}" "$*" >&2
}

log_err() {
    printf '%s[FAIL]%s %s\n' "${C_RED}${C_BOLD}" "${C_RESET}" "$*" >&2
}

die() {
    log_err "$*"
    exit 1
}

student_home() {
    if [[ -n "${SUDO_USER:-}" && "${SUDO_USER}" != "root" ]]; then
        getent passwd "${SUDO_USER}" | cut -d: -f6
    elif [[ "$(id -u)" -ne 0 ]]; then
        printf '%s\n' "${HOME}"
    else
        getent passwd student 2>/dev/null | cut -d: -f6 || printf '/home/student\n'
    fi
}

do188_labs_dir() {
    printf '%s/DO188/labs\n' "$(student_home)"
}

do188_solutions_dir() {
    printf '%s/DO188/solutions\n' "$(student_home)"
}

do188_state_dir() {
    printf '%s/.do188-lab\n' "$(student_home)"
}

run_privileged() {
    if [[ "$(id -u)" -eq 0 ]]; then
        "$@"
    elif command -v sudo >/dev/null 2>&1; then
        sudo "$@"
    else
        die "This operation requires root privileges (sudo not found): $*"
    fi
}

ensure_do188_dirs() {
    mkdir -p "$(do188_labs_dir)" "$(do188_solutions_dir)" "$(do188_state_dir)"
}

list_lab_dirs() {
    find "${LAB_LABS_DIR}" -mindepth 1 -maxdepth 1 -type d | sort
}

resolve_lab_dir() {
    local target="$1"
    local d
    for d in $(list_lab_dirs); do
        if [[ "$(basename "${d}")" == "${target}" ]]; then
            printf '%s\n' "${d}"
            return 0
        fi
    done
    return 1
}
