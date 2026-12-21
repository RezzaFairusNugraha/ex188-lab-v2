#!/usr/bin/env bash
# Grading & live-watch assertion library for ex188-lab-v2 (DO188 style).

if [[ -n "${_DO188_GRADE_LOADED:-}" ]]; then
    return 0
fi
readonly _DO188_GRADE_LOADED=1

source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/common.sh"

GRADE_LAB_ID=""
GRADE_PASS=0
GRADE_FAIL=0
GRADE_TOTAL=0

grade_init() {
    GRADE_LAB_ID="$1"
    GRADE_PASS=0
    GRADE_FAIL=0
    GRADE_TOTAL=0
    if [[ "${DO188_WATCH:-0}" == "1" ]]; then
        printf '%sEvaluating Lab: %s%s %s(live watch - Ctrl+C to stop)%s\n' \
            "${C_BOLD}${C_CYAN}" "${GRADE_LAB_ID}" "${C_RESET}" "${C_DIM}" "${C_RESET}"
    else
        log_header "Evaluating Lab: ${GRADE_LAB_ID}"
    fi
}

pass_check() {
    local desc="$1"
    ((GRADE_PASS += 1))
    ((GRADE_TOTAL += 1))
    printf '  %s[PASS]%s %s\n' "${C_GREEN}${C_BOLD}" "${C_RESET}" "${desc}"
}

fail_check() {
    local desc="$1"
    local reason="${2:-}"
    ((GRADE_FAIL += 1))
    ((GRADE_TOTAL += 1))
    if [[ "${DO188_WATCH:-0}" == "1" ]]; then
        printf '  %s[WAIT]%s %s %s(%s)%s\n' "${C_YELLOW}${C_BOLD}" "${C_RESET}" "${desc}" "${C_DIM}" "${reason}" "${C_RESET}"
    else
        printf '  %s[FAIL]%s %s\n' "${C_RED}${C_BOLD}" "${C_RESET}" "${desc}"
        if [[ -n "${reason}" ]]; then
            printf '         %sReason:%s %s\n' "${C_YELLOW}" "${C_RESET}" "${reason}"
        fi
    fi
}

check_cmd() {
    local desc="$1"
    local fail_reason="$2"
    shift 2
    if "$@" >/dev/null 2>&1; then
        pass_check "${desc}"
    else
        fail_check "${desc}" "${fail_reason}"
    fi
}

assert_file_exists() {
    local path="$1"
    local desc="${2:-File ${path} exists}"
    if [[ -f "${path}" ]]; then
        pass_check "${desc}"
    else
        fail_check "${desc}" "missing file '${path}'"
    fi
}

assert_file_contains() {
    local path="$1"
    local regex="$2"
    local desc="${3:-${path} matches pattern}"
    if [[ ! -f "${path}" ]]; then
        fail_check "${desc}" "missing file '${path}'"
        return
    fi
    if grep -Eq -- "${regex}" "${path}"; then
        pass_check "${desc}"
    else
        fail_check "${desc}" "'${path}' does not match '${regex}'"
    fi
}

assert_image_exists() {
    local image="$1"
    local desc="${2:-Image ${image} exists locally}"
    if podman image exists "${image}" >/dev/null 2>&1; then
        pass_check "${desc}"
    else
        fail_check "${desc}" "image '${image}' not found"
    fi
}

assert_container_running() {
    local name="$1"
    local desc="${2:-Container '${name}' is running}"
    local state
    state="$(podman inspect --format '{{.State.Running}}' "${name}" 2>/dev/null || printf 'missing')"
    if [[ "${state}" == "true" ]]; then
        pass_check "${desc}"
    else
        fail_check "${desc}" "container '${name}' is not running (state=${state})"
    fi
}

assert_container_env() {
    local name="$1"
    local kv="$2"
    local desc="${3:-Container '${name}' has env ${kv}}"
    if podman inspect --format '{{range .Config.Env}}{{println .}}{{end}}' "${name}" 2>/dev/null | grep -Fxq "${kv}"; then
        pass_check "${desc}"
    else
        fail_check "${desc}" "missing env '${kv}' on '${name}'"
    fi
}

assert_container_port() {
    local name="$1"
    local host_port="$2"
    local cont_port="$3"
    local desc="${4:-Container '${name}' publishes ${host_port}:${cont_port}}"
    if podman port "${name}" "${cont_port}" 2>/dev/null | grep -qE ":${host_port}(\$|[[:space:]])"; then
        pass_check "${desc}"
    else
        fail_check "${desc}" "port ${host_port}->${cont_port} not mapped on '${name}'"
    fi
}

assert_http_ok() {
    local url="$1"
    local expected_regex="${2:-.}"
    local desc="${3:-HTTP GET ${url} returns 200}"
    local body
    if body="$(curl -fsSk --max-time 4 "${url}" 2>/dev/null)"; then
        if printf '%s' "${body}" | grep -Eq -- "${expected_regex}"; then
            pass_check "${desc}"
        else
            fail_check "${desc}" "response from '${url}' did not match '${expected_regex}'"
        fi
    else
        fail_check "${desc}" "curl failed against '${url}'"
    fi
}

grade_finish() {
    hr
    if [[ "${GRADE_FAIL}" -eq 0 ]]; then
        printf '%sAll objectives passing (%d/%d).%s\n' \
            "${C_GREEN}${C_BOLD}" "${GRADE_PASS}" "${GRADE_TOTAL}" "${C_RESET}"
        return 0
    else
        printf '%sStatus: %d/%d passing (%d remaining).%s\n' \
            "${C_YELLOW}${C_BOLD}" "${GRADE_PASS}" "${GRADE_TOTAL}" "${GRADE_FAIL}" "${C_RESET}"
        return 1
    fi
}
