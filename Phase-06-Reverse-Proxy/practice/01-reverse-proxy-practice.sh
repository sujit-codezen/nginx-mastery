#!/usr/bin/env bash
# Practice 6.1 — Reverse Proxy
# Objective: generate a reverse-proxy server block (proxy_pass to a backend plus
#            proxy_set_header Host/X-Real-IP/X-Forwarded-*) into a temp dir.

# Part 1 (worked example) ------------------------------------------------------
# Create an isolated temp directory.
TMPDIR=$(mktemp -d)
echo "Working in temp dir: $TMPDIR"

# Write the reverse-proxy config with upstream + headers + websocket.
cat > "$TMPDIR/nginx.conf" <<'EOF'
# Reverse proxy: forward to a backend with correct headers + WebSocket support.
events { worker_connections 1024; }

http {
    upstream backend {
        server 127.0.0.1:8000;
        server 127.0.0.1:8001;
    }

    server {
        listen 80;
        server_name api.example.com;

        location / {
            proxy_pass http://backend;
            proxy_set_header Host $host;
            proxy_set_header X-Real-IP $remote_addr;
            proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
            proxy_set_header X-Forwarded-Proto $scheme;
            proxy_read_timeout 60s;
            proxy_connect_timeout 5s;
        }

        location /ws/ {
            proxy_pass http://backend;
            proxy_http_version 1.1;
            proxy_set_header Upgrade $http_upgrade;
            proxy_set_header Connection "upgrade";
            proxy_buffering off;
        }
    }
}
EOF

# Part 2 (YOUR TURN) -----------------------------------------------------------
# TODO: add `proxy_redirect http://backend/ /;` inside location / and re-run.
# Hint: this rewrites backend Location headers to match the public URL.

# Validate if nginx is available; otherwise print the config.
if command -v nginx >/dev/null 2>&1; then
    echo "nginx found — validating: nginx -t -c $TMPDIR/nginx.conf"
    nginx -t -c "$TMPDIR/nginx.conf"
else
    echo "nginx is NOT installed — generated config:"
    echo "------------------------------------------------------------"
    cat "$TMPDIR/nginx.conf"
    echo "------------------------------------------------------------"
    echo "Install nginx to validate (e.g. apt install nginx)."
fi

# Clean up the temp dir.
rm -rf "$TMPDIR"
echo "Done. Exited cleanly."
exit 0
