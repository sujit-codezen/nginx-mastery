#!/usr/bin/env bash
# Practice 26.1 — Flask Deployment
# Objective: generate a Flask nginx config (proxy to gunicorn + static location +
#            security headers) into a temp dir and validate if nginx is present.
#            Never touches system nginx.

# Part 1 (worked example) ------------------------------------------------------
# Create an isolated temp dir for generated files.
TMPDIR=$(mktemp -d)
echo "Working in temp dir: $TMPDIR"

# Write a Flask deployment config with static location and security headers.
cat > "$TMPDIR/nginx.conf" <<'EOF'
# Flask deployment: proxy to Gunicorn + static files + security headers
upstream flask {
    server 127.0.0.1:8000;
}

server {
    listen 80;
    server_name app.example.com;

    location /static/ {
        alias /srv/app/static/;
        expires 30d;
        access_log off;
    }

    location / {
        proxy_pass http://flask;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_read_timeout 30s;
    }

    add_header X-Content-Type-Options nosniff;
    add_header X-Frame-Options SAMEORIGIN;
    add_header Referrer-Policy strict-origin-when-cross-origin;
}
EOF

# Part 2 (YOUR TURN) -----------------------------------------------------------
# TODO: add a server for www.app.example.com that 301-redirects to app.example.com.
# Hint: `server { server_name www.app.example.com; return 301 https://app.example.com$request_uri; }`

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
