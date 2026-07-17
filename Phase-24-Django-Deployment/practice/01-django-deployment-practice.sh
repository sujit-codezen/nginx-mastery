#!/usr/bin/env bash
# Practice 24.1 — Django Deployment
# Objective: generate a full Django nginx config (gunicorn proxy + static/media
#            locations + SSL + headers + cache) into a temp dir and validate if
#            nginx is present. Never touches system nginx.

# Part 1 (worked example) ------------------------------------------------------
# Create an isolated temp dir for generated files.
TMPDIR=$(mktemp -d)
echo "Working in temp dir: $TMPDIR"

# Write a complete Django deployment config.
cat > "$TMPDIR/nginx.conf" <<'EOF'
# Django deployment: proxy to Gunicorn + serve static/media + SSL + headers
upstream django {
    server 127.0.0.1:8000;
}

server {
    listen 443 ssl;
    server_name example.com;

    ssl_certificate     /etc/nginx/ssl/example.com.crt;
    ssl_certificate_key /etc/nginx/ssl/example.com.key;

    client_max_body_size 20m;

    location /static/ {
        alias /srv/app/static/;
        expires 30d;
        access_log off;
    }

    location /media/ {
        alias /srv/app/media/;
        expires 7d;
    }

    location / {
        proxy_pass http://django;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }

    add_header X-Content-Type-Options nosniff;
    add_header X-Frame-Options DENY;
    gzip on;
}
EOF

# Part 2 (YOUR TURN) -----------------------------------------------------------
# TODO: add a port-80 server that 301-redirects everything to https.
# Hint: `server { listen 80; return 301 https://$host$request_uri; }` then re-run.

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
