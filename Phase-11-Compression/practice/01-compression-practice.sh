#!/usr/bin/env bash
# =============================================================
# Phase 11 — Compression Practice
# Generates Gzip + Brotli compression config into a temp dir
# and validates with nginx -t if available.
# Never modifies the system nginx config. Always exits 0.
# =============================================================

# Part 1 — Worked example: gzip + brotli config
# Create a temp dir for the generated config
WORK=$(mktemp -d)
echo "Working in temp dir: $WORK"

# Write compression directives inside an http block
cat > "$WORK/nginx.conf" <<'EOF'
# Phase 11 compression config (self-contained example)
events {}

http {
    # Gzip
    gzip on;
    gzip_comp_level 5;
    gzip_min_length 1024;
    gzip_types text/plain text/css application/json application/javascript text/xml;
    gzip_proxied any;

    # Brotli (requires ngx_brotli module)
    brotli on;
    brotli_comp_level 6;
    brotli_types text/plain text/css application/json application/javascript text/xml;

    server {
        listen 80;
        server_name example.com;
        location / { root /var/www/html; }
    }
}
EOF

# Part 2 — YOUR TURN: add a MIME type or change compression level
# Hint: add application/xml to gzip_types or tune brotli_comp_level.
echo "--- Generated nginx.conf ---"
cat "$WORK/nginx.conf"

# Validate only if nginx is installed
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
