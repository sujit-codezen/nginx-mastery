#!/usr/bin/env bash
# Practice 4.1 — Server Blocks
# Objective: generate 2 named server blocks (example.com + api.example.com) plus a
#            default_server catch-all into a temp dir and validate if nginx is installed.

# Part 1 (worked example) ------------------------------------------------------
# Create an isolated temp directory.
TMPDIR=$(mktemp -d)
echo "Working in temp dir: $TMPDIR"

# Write the multi-domain virtual-host config.
cat > "$TMPDIR/nginx.conf" <<'EOF'
# Server blocks: default_server + example.com + api.example.com
events { worker_connections 1024; }

http {
    server {
        listen 80 default_server;
        server_name _;
        return 444;   # drop hosts with no matching server_name
    }

    server {
        listen 80;
        server_name example.com www.example.com;
        root /var/www/example;
        index index.html;
    }

    server {
        listen 80;
        server_name api.example.com;
        root /var/www/api;
        location / {
            proxy_pass http://127.0.0.1:8000;
        }
    }
}
EOF

# Part 2 (YOUR TURN) -----------------------------------------------------------
# TODO: add a third server block for blog.example.com serving /var/www/blog.
# Hint: copy the example.com block and change server_name + root.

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
