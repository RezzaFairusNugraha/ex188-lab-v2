#!/usr/bin/env bash
set -euo pipefail
LAB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${LAB_DIR}/../../lib/common.sh"

WORK="$(do188_labs_dir)/comprehensive-review"
bash "${LAB_DIR}/reset.sh" >/dev/null 2>&1 || true
mkdir -p "${WORK}/beeper-backend" "${WORK}/beeper-ui/src"

cat > "${WORK}/beeper-backend/go.mod" <<'EOF'
module beeper-api

go 1.22
EOF

cat > "${WORK}/beeper-backend/main.go" <<'EOF'
package main

import (
	"encoding/json"
	"fmt"
	"net"
	"net/http"
	"os"
	"sync"
	"time"
)

type Beep struct {
	ID      int    `json:"id"`
	Message string `json:"message"`
}

var (
	mu    sync.Mutex
	beeps = []Beep{{ID: 1, Message: "Welcome to Beeper on Podman!"}}
)

func dbReachable(host string) bool {
	conn, err := net.DialTimeout("tcp", fmt.Sprintf("%s:5432", host), 2*time.Second)
	if err != nil {
		return false
	}
	conn.Close()
	return true
}

func main() {
	dbHost := os.Getenv("DB_HOST")
	if dbHost == "" {
		dbHost = "beeper-db"
	}

	http.HandleFunc("/api/beeps", func(w http.ResponseWriter, r *http.Request) {
		if !dbReachable(dbHost) {
			http.Error(w, `{"error":"cannot reach beeper-db:5432"}`, http.StatusServiceUnavailable)
			return
		}
		w.Header().Set("Content-Type", "application/json")
		if r.Method == http.MethodPost {
			msg := r.URL.Query().Get("msg")
			if msg == "" {
				msg = "Hello from Beeper!"
			}
			mu.Lock()
			b := Beep{ID: len(beeps) + 1, Message: msg}
			beeps = append(beeps, b)
			mu.Unlock()
			w.WriteHeader(http.StatusCreated)
			_ = json.NewEncoder(w).Encode(b)
			return
		}
		mu.Lock()
		defer mu.Unlock()
		_ = json.NewEncoder(w).Encode(map[string]any{"db_host": dbHost, "beeps": beeps})
	})

	_ = http.ListenAndServe(":8080", nil)
}
EOF

cat > "${WORK}/beeper-ui/package.json" <<'EOF'
{
  "name": "beeper-ui",
  "version": "1.0.0",
  "scripts": {
    "build": "node build.js"
  }
}
EOF

cat > "${WORK}/beeper-ui/build.js" <<'EOF'
const fs = require('fs');
const path = require('path');
fs.mkdirSync(path.join(__dirname, 'dist'), { recursive: true });
fs.copyFileSync(path.join(__dirname, 'src', 'index.html'), path.join(__dirname, 'dist', 'index.html'));
console.log('Built dist/index.html');
EOF

cat > "${WORK}/beeper-ui/src/index.html" <<'EOF'
<!DOCTYPE html>
<html>
<head><title>Beeper Social</title></head>
<body>
  <h1>Beeper_3Tier_OK</h1>
  <p>3-Tier Podman App (DB + Multi-stage Go API + Multi-stage NGINX UI)</p>
</body>
</html>
EOF

cat > "${WORK}/beeper-ui/nginx.conf" <<'EOF'
pid /tmp/nginx.pid;
worker_processes 1;
events { worker_connections 1024; }
http {
  include /etc/nginx/mime.types;
  server {
    listen 8080;
    root /usr/share/nginx/html;
    index index.html;

    location /api/ {
      proxy_pass http://beeper-api:8080;
    }
    location / {
      try_files $uri $uri/ /index.html;
    }
  }
}
EOF
