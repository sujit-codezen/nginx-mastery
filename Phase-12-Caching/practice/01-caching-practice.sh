#!/usr/bin/env bash
# =============================================================
# Phase 12 — Caching Practice
# Generates proxy_cache + browser cache config into a temp dir
# and validates with nginx -t if available.
# Never modifies the system nginx config. Always exits 0.
# =============================================================

# Part 1 — Worked example: proxy cache + browser cache
# Create a temp dir for the generated config
WORK=$(mktemp -d)
echo "Working in temp dir: $WORK"

# Write caching config: proxy_cache_path + Cache-Control/expires
cat > "$WORK/nginx.conf" <<'EOF'
# Phase 12 caching config (self-contained example)
events {}

http {
    # On-disk proxy cache storage zone
    proxy_cache_path /var/cache/nginx levels=1:2 keys_zone=mycache:10m max_size=1g inactive=60m;

    server {
        listen 80;
        server_name example.com;

        # Browser caching for static assets
        location /static/ {
            add_header Cache-Control "public, max-age=86400";
            expires 1d;
            root /var/www/html;
        }

        # Proxy caching for dynamic content
        location / {
            proxy_cache mycache;
            proxy_cache_valid 200 30s;
            add_header X-Cache $upstream_cache_status;
            proxy_pass http://127.0.0.1:8000;
        }
    }
}
EOF

# Part 2 — YOUR TURN: change proxy_cache_valid time or add a micro cache
# Hint: add a location /api/ with a 5s cache for spike protection.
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
