#!/usr/bin/env bash
# =============================================================
# Phase 10 — Redirects Practice
# Generates HTTP->HTTPS and www->non-www redirect server blocks
# into a temp dir and validates with nginx -t if available.
# Never modifies the system nginx config. Always exits 0.
# =============================================================

# Part 1 — Worked example: redirect server blocks
# Make a temp dir to hold the generated config
WORK=$(mktemp -d)
echo "Working in temp dir: $WORK"

# Write redirect blocks: port 80 -> 443, www -> non-www
cat > "$WORK/nginx.conf" <<'EOF'
# Phase 10 redirect server blocks (self-contained example)
events {}

http {
    # Force all HTTP traffic to HTTPS
    server {
        listen 80;
        server_name example.com www.example.com;
        return 301 https://example.com$request_uri;
    }

    # Normalize www -> non-www on HTTPS
    server {
        listen 443 ssl;
        server_name www.example.com;
        ssl_certificate     /etc/letsencrypt/live/example.com/fullchain.pem;
        ssl_certificate_key /etc/letsencrypt/live/example.com/privkey.pem;
        return 301 https://example.com$request_uri;
    }

    # Canonical host (site config would live here)
    server {
        listen 443 ssl;
        server_name example.com;
        ssl_certificate     /etc/letsencrypt/live/example.com/fullchain.pem;
        ssl_certificate_key /etc/letsencrypt/live/example.com/privkey.pem;
        location / { root /var/www/html; }
    }
}
EOF

# Part 2 — YOUR TURN: add a 302 temporary redirect for a maintenance path
# Hint: add a location that returns 302 to a /maintenance page.
echo "--- Generated nginx.conf ---"
cat "$WORK/nginx.conf"

# Validate only if nginx is present
if command -v nginx >/dev/null 2>&1; then
    echo "--- Validating with nginx -t ---"
    nginx -t -c "$WORK/nginx.conf" || echo "(validation reported issues — check config)"
else
    echo "NOTE: nginx is not installed on this system."
    echo "The config above is ready to use once nginx is present."
fi

# Clean up
rm -rf "$WORK"
exit 0
