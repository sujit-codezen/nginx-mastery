#!/usr/bin/env bash
# Practice 29.1 — Performance Optimization
# Objective: generate a performance-tuned nginx.conf (worker_processes auto,
#            worker_connections, sendfile on, open_file_cache, tcp_nopush,
#            keepalive_timeout) into a temp dir and validate if nginx is present.
#            Never touches system nginx.

# Part 1 (worked example) ------------------------------------------------------
# Create an isolated temp dir for generated files.
TMPDIR=$(mktemp -d)
echo "Working in temp dir: $TMPDIR"

# Write a performance-tuned core configuration.
cat > "$TMPDIR/nginx.conf" <<'EOF'
# Performance-tuned nginx core
worker_processes auto;

events {
    worker_connections 10240;
    use epoll;
    multi_accept on;
}

http {
    sendfile on;
    tcp_nopush on;
    tcp_nodelay on;

    keepalive_timeout 65;
    client_body_timeout 12s;
    client_header_timeout 12s;

    open_file_cache max=10000 inactive=60s;
    open_file_cache_valid 60s;
    open_file_cache_min_uses 2;
    open_file_cache_errors on;

    gzip on;

    server {
        listen 80;
        server_name _;
        location / { return 200 "optimized\n"; }
    }
}
EOF

# Part 2 (YOUR TURN) -----------------------------------------------------------
# TODO: add `server_tokens off;` at the http level to reduce header bloat.
# Hint: place it inside the http block, then re-run to validate.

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
