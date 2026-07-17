#!/usr/bin/env bash
# Practice 8.1 — Media Files
# Objective: generate a media server block (alias to /uploads + internal redirect
#            pattern) into a temp dir and validate it if nginx is installed.

# Part 1 (worked example) ------------------------------------------------------
# Create an isolated temp directory.
TMPDIR=$(mktemp -d)
echo "Working in temp dir: $TMPDIR"

# Write the media-serving config: public + protected (internal) locations.
cat > "$TMPDIR/nginx.conf" <<'EOF'
# Media files: public cached assets + protected (internal-only) downloads.
events { worker_connections 1024; }

http {
    server {
        listen 80;
        server_name media.example.com;

        location /public/ {
            alias /var/www/uploads/public/;
            expires 7d;
            add_header Cache-Control "public";
        }

        location /protected/ {
            alias /var/www/uploads/protected/;
            internal;   # only reachable via X-Accel-Redirect from the app
        }

        location /download {
            proxy_pass http://127.0.0.1:8000;   # app authorizes, sends header
        }
    }
}
EOF

# Part 2 (YOUR TURN) -----------------------------------------------------------
# TODO: enable `sendfile on;` at the http{} level to optimize file transfers.
# Hint: add `sendfile on;` just inside the http{} block above.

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
