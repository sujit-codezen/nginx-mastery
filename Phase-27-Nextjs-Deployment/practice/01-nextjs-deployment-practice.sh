#!/usr/bin/env bash
# Practice 27.1 — Next.js Deployment
# Objective: generate a Next.js nginx config (proxy to node :3000 + static/_next
#            location + gzip) into a temp dir and validate if nginx is present.
#            Never touches system nginx.

# Part 1 (worked example) ------------------------------------------------------
# Create an isolated temp dir for generated files.
TMPDIR=$(mktemp -d)
echo "Working in temp dir: $TMPDIR"

# Write a Next.js deployment config proxying Node and caching /_next/static/.
cat > "$TMPDIR/nginx.conf" <<'EOF'
# Next.js deployment: proxy Node :3000 + cache /_next/static/ + gzip
upstream nextjs {
    server 127.0.0.1:3000;
}

server {
    listen 80;
    server_name site.example.com;

    gzip on;
    gzip_types text/plain application/json text/html;

    location /_next/static/ {
        proxy_pass http://nextjs;
        proxy_http_version 1.1;
        expires 365d;
        add_header Cache-Control "public, immutable";
    }

    location / {
        proxy_pass http://nextjs;
        proxy_http_version 1.1;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_read_timeout 60s;
    }
}
EOF

# Part 2 (YOUR TURN) -----------------------------------------------------------
# TODO: add a `location /healthz { return 200 "ok"; }` block for liveness probes.
# Hint: place it at server level (it returns immediately, no proxy needed).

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
