#!/usr/bin/env bash
# Practice 28.1 — Enterprise Architecture
# Objective: generate a complete SaaS nginx config (upstream + SSL + static + API
#            location + health endpoint) into a temp dir and validate if nginx is
#            present. Never touches system nginx.

# Part 1 (worked example) ------------------------------------------------------
# Create an isolated temp dir for generated files.
TMPDIR=$(mktemp -d)
echo "Working in temp dir: $TMPDIR"

# Write a full enterprise SaaS edge config.
cat > "$TMPDIR/nginx.conf" <<'EOF'
# Enterprise SaaS edge: upstream + SSL + static + API + health endpoint
upstream api_nodes {
    least_conn;
    server 10.0.1.11:8000;
    server 10.0.1.12:8000;
}

server {
    listen 443 ssl;
    server_name saas.example.com;

    ssl_certificate     /etc/nginx/ssl/saas.crt;
    ssl_certificate_key /etc/nginx/ssl/saas.key;

    client_max_body_size 25m;

    location /healthz {
        return 200 "ok";
    }

    location /static/ {
        alias /srv/saas/static/;
        expires 30d;
        access_log off;
    }

    location /api/ {
        proxy_pass http://api_nodes;
        proxy_http_version 1.1;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_read_timeout 30s;
    }

    location / {
        root /srv/saas/spa;
        try_files $uri $uri/ /index.html;
    }

    add_header X-Content-Type-Options nosniff;
    add_header Strict-Transport-Security "max-age=31536000";
}
EOF

# Part 2 (YOUR TURN) -----------------------------------------------------------
# TODO: add per-tenant routing for tenant1.saas.example.com to a dedicated upstream.
# Hint: define a second `upstream tenant1_nodes {...}` and a `server_name
#       tenant1.saas.example.com;` server block, then re-run.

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
