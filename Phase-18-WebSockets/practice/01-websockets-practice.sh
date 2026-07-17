#!/usr/bin/env bash
# Practice 18.1 — WebSockets
# Objective: generate a WebSocket proxy server block (Upgrade/Connection headers +
#            a map for $http_upgrade) into a temp dir and validate if nginx is present.
#            Never touches system nginx.

# Part 1 (worked example) ------------------------------------------------------
# Create an isolated temp dir for generated files.
TMPDIR=$(mktemp -d)
echo "Working in temp dir: $TMPDIR"

# Write a config that proxies WebSocket traffic (Django Channels / Socket.IO).
cat > "$TMPDIR/nginx.conf" <<'EOF'
# WebSocket proxy: map Upgrade header then forward /ws/ and /socket.io/
map $http_upgrade $connection_upgrade {
    default upgrade;
    ''      close;
}

upstream chat_backend {
    server 127.0.0.1:8000;
}

server {
    listen 80;
    server_name chat.example.com;

    location /ws/ {
        proxy_pass http://chat_backend;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection $connection_upgrade;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_read_timeout 3600s;
        proxy_buffering off;
    }

    location /socket.io/ {
        proxy_pass http://chat_backend;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection $connection_upgrade;
        proxy_set_header Host $host;
        proxy_read_timeout 3600s;
    }
}
EOF

# Part 2 (YOUR TURN) -----------------------------------------------------------
# TODO: add a second location /notifications/ that proxies another upstream port.
# Hint: copy the /ws/ block, change the path and proxy_pass target, then re-run.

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
