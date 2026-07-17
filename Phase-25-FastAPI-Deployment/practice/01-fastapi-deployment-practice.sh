#!/usr/bin/env bash
# Practice 25.1 — FastAPI Deployment
# Objective: generate a FastAPI nginx config (proxy to uvicorn, timeouts, gzip)
#            into a temp dir and validate if nginx is present. Never touches system nginx.

# Part 1 (worked example) ------------------------------------------------------
# Create an isolated temp dir for generated files.
TMPDIR=$(mktemp -d)
echo "Working in temp dir: $TMPDIR"

# Write a FastAPI reverse-proxy config with timeouts and gzip.
cat > "$TMPDIR/nginx.conf" <<'EOF'
# FastAPI deployment: proxy to Uvicorn + timeouts + gzip compression
upstream fastapi {
    server 127.0.0.1:8000;
}

server {
    listen 80;
    server_name api.example.com;

    gzip on;
    gzip_types application/json;

    location / {
        proxy_pass http://fastapi;
        proxy_http_version 1.1;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_connect_timeout 5s;
        proxy_read_timeout 30s;
    }
}
EOF

# Part 2 (YOUR TURN) -----------------------------------------------------------
# TODO: add `client_max_body_size 10m;` for file-upload endpoints, then re-run.
# Hint: place it at server level so large JSON/file bodies are accepted.

# Validate if nginx is available; otherwise print the generated config.
if command -v nginx >/dev/null 2>&1; then
    echo "nginx found — validating config with: nginx -t -c $TMPDIR/nginx.conf"
    nginx -t -c "$TMPDIR/nginx.conf"
else
    echo "nginx is NOT installed — here is the generated config:"
    echo "------------------------------------------------------------"
    cat "$TMPDIR/nginx.conf"
    echo "------------------------------------------------------------"
    echo "Install nginx (e.g. 'docker run --rm -p 8080:80 nginx:stable') to validate."
fi

# Clean up the temp dir.
rm -rf "$TMPDIR"
echo "Done. Exited cleanly."
exit 0
