#!/usr/bin/env bash
# Local DO188-style registry helper:
#   registry.ocp4.example.com:8443 -> HTTPS TLS + htpasswd auth (developer:developer, student:redhat123)

if [[ -n "${_DO188_REGISTRY_LOADED:-}" ]]; then
    return 0
fi
readonly _DO188_REGISTRY_LOADED=1

source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/common.sh"

REG_IMAGE="${REG_IMAGE:-docker.io/library/registry:2}"
REG_STATE_ROOT="${REG_STATE_ROOT:-/opt/ex188-lab-v2/registries}"
REG_HOST="registry.ocp4.example.com:8443"
REG_DOMAIN="registry.ocp4.example.com"

export REG_IMAGE REG_STATE_ROOT REG_HOST REG_DOMAIN

registry_ensure_hosts() {
    if ! grep -qE "[[:space:]]${REG_DOMAIN}([[:space:]]|\$)" /etc/hosts 2>/dev/null; then
        log_info "Adding ${REG_DOMAIN} to /etc/hosts..."
        printf '127.0.0.1 %s\n' "${REG_DOMAIN}" | run_privileged tee -a /etc/hosts >/dev/null
    fi
}

registry_generate_certs_and_auth() {
    run_privileged mkdir -p "${LAB_CERTS_DIR}" "${REG_STATE_ROOT}/auth" "${REG_STATE_ROOT}/data-8443"

    if [[ ! -f "${LAB_CERTS_DIR}/ca.crt" ]]; then
        log_info "Generating DO188 Lab Root CA & TLS certificates for ${REG_DOMAIN}..."
        local tmpdir
        tmpdir="$(mktemp -d)"

        openssl req -x509 -newkey rsa:4096 -days 3650 -nodes \
            -subj "/CN=DO188 Practice Root CA/O=EX188 Lab v2" \
            -keyout "${tmpdir}/ca.key" -out "${tmpdir}/ca.crt" >/dev/null 2>&1

        cat > "${tmpdir}/san.cnf" <<'EOF'
[req]
distinguished_name = req_distinguished_name
req_extensions = v3_req
prompt = no

[req_distinguished_name]
CN = registry.ocp4.example.com

[v3_req]
keyUsage = digitalSignature, keyEncipherment
extendedKeyUsage = serverAuth
subjectAltName = @alt_names

[alt_names]
DNS.1 = localhost
DNS.2 = registry.ocp4.example.com
IP.1 = 127.0.0.1
EOF
        openssl req -newkey rsa:2048 -nodes \
            -keyout "${tmpdir}/registry.key" \
            -out "${tmpdir}/registry.csr" \
            -config "${tmpdir}/san.cnf" >/dev/null 2>&1

        openssl x509 -req -in "${tmpdir}/registry.csr" \
            -CA "${tmpdir}/ca.crt" -CAkey "${tmpdir}/ca.key" -CAcreateserial \
            -out "${tmpdir}/registry.crt" -days 3650 \
            -extensions v3_req -extfile "${tmpdir}/san.cnf" >/dev/null 2>&1

        run_privileged install -m 0644 "${tmpdir}/ca.crt" "${LAB_CERTS_DIR}/ca.crt"
        run_privileged install -m 0644 "${tmpdir}/registry.crt" "${LAB_CERTS_DIR}/registry.crt"
        run_privileged install -m 0644 "${tmpdir}/registry.key" "${LAB_CERTS_DIR}/registry.key"
        rm -rf "${tmpdir}"
    fi

    if [[ ! -f "${REG_STATE_ROOT}/auth/htpasswd" ]]; then
        log_info "Generating htpasswd credentials (developer:developer, student:redhat123)..."
        local tmp_ht
        tmp_ht="$(mktemp)"
        htpasswd -Bbn developer developer > "${tmp_ht}"
        htpasswd -Bbn student redhat123 >> "${tmp_ht}"
        run_privileged install -m 0644 "${tmp_ht}" "${REG_STATE_ROOT}/auth/htpasswd"
        rm -f "${tmp_ht}"
    fi
}

registry_trust_ca() {
    run_privileged mkdir -p "/etc/containers/certs.d/${REG_HOST}"
    run_privileged install -m 0644 "${LAB_CERTS_DIR}/ca.crt" "/etc/containers/certs.d/${REG_HOST}/ca.crt"
}

registry_start() {
    registry_ensure_hosts
    registry_generate_certs_and_auth
    registry_trust_ca

    if ! run_privileged podman inspect do188-reg-8443 >/dev/null 2>&1; then
        log_info "Starting local DO188 registry at https://${REG_HOST}..."
        run_privileged podman run -d --name do188-reg-8443 --restart=always \
            -p 8443:5000 \
            -v "${REG_STATE_ROOT}/data-8443:/var/lib/registry:Z" \
            -v "${LAB_CERTS_DIR}:/certs:ro,Z" \
            -v "${REG_STATE_ROOT}/auth:/auth:ro,Z" \
            -e REGISTRY_HTTP_TLS_CERTIFICATE=/certs/registry.crt \
            -e REGISTRY_HTTP_TLS_KEY=/certs/registry.key \
            -e REGISTRY_AUTH=htpasswd \
            -e "REGISTRY_AUTH_HTPASSWD_REALM=DO188 Registry" \
            -e REGISTRY_AUTH_HTPASSWD_PATH=/auth/htpasswd \
            -e REGISTRY_STORAGE_DELETE_ENABLED=true \
            "${REG_IMAGE}" >/dev/null
    elif [[ "$(run_privileged podman inspect -f '{{.State.Running}}' do188-reg-8443 2>/dev/null)" != "true" ]]; then
        run_privileged podman start do188-reg-8443 >/dev/null
    fi
}

registry_push_image() {
    local local_ref="$1"
    local remote_repo="$2"
    local auth_tmp
    auth_tmp="$(mktemp)"
    printf '{}' > "${auth_tmp}"
    podman login --authfile "${auth_tmp}" -u developer -p developer "${REG_HOST}" >/dev/null
    podman tag "${local_ref}" "${REG_HOST}/${remote_repo}"
    podman push --remove-signatures --authfile "${auth_tmp}" "${REG_HOST}/${remote_repo}" >/dev/null
    podman rmi "${REG_HOST}/${remote_repo}" >/dev/null 2>&1 || true
    rm -f "${auth_tmp}"
}
