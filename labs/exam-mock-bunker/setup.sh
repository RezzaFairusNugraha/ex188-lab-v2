#!/usr/bin/env bash
set -euo pipefail
LAB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${LAB_DIR}/../../lib/common.sh"
source "${LAB_DIR}/../../lib/registry.sh"

registry_start
WORK="$(do188_labs_dir)/exam-mock-bunker"
bash "${LAB_DIR}/reset.sh" >/dev/null 2>&1 || true
mkdir -p "${WORK}/api" "${WORK}/public"

printf 'BunkerBuildSecret_9944' > "${WORK}/api/build-key.txt"

cat > "${WORK}/api/go.mod" <<'EOF'
module bunker-api

go 1.22
EOF

cat > "${WORK}/api/main.go" <<'EOF'
package main

import (
	"encoding/json"
	"net"
	"net/http"
	"os"
	"strings"
	"time"
)

func main() {
	redisHost := os.Getenv("REDIS_HOST")
	if redisHost == "" {
		redisHost = "127.0.0.1"
	}
	digestBytes, _ := os.ReadFile("/etc/build-digest")
	digest := strings.TrimSpace(string(digestBytes))

	http.HandleFunc("/healthz", func(w http.ResponseWriter, r *http.Request) {
		c, err := net.DialTimeout("tcp", redisHost+":6379", 2*time.Second)
		redisOK := err == nil
		if c != nil {
			c.Close()
		}
		w.Header().Set("Content-Type", "application/json")
		if !redisOK {
			w.WriteHeader(http.StatusServiceUnavailable)
		}
		_ = json.NewEncoder(w).Encode(map[string]any{
			"status":       "ok",
			"redis_ok":     redisOK,
			"build_digest": digest,
		})
	})

	_ = http.ListenAndServe(":8080", nil)
}
EOF

cat > "${WORK}/public/index.html" <<'EOF'
<!DOCTYPE html>
<html><body><h1>EX188_BUNKER_STATIC_OK</h1></body></html>
EOF
