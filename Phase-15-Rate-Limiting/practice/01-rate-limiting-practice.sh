#!/usr/bin/env bash
# =============================================================
# Phase 15 — Rate Limiting Practice
# Generates limit_req_zone + limit_req config into a temp dir
# and validates with nginx -t if available.
# Never modifies the system nginx config. Always exits 0.
# =============================================================

# Part 1 — Worked example: request + connection rate limits
# Create a temp dir for the generated config
WORK=$(mktemp -d)
echo "Working in temp dir: $WORK"

# Write rate-limit zones and tight limits on sensitive paths
cat > "$WORK/nginx.conf" <<'EOF'
# Phase 15 rate limiting config (self-contained example)
events {}

http {
    # 10 requests/sec per client IP
    limit_req_zone $binary_remote_addr zone=api:10m rate=10r/s;
    limit_conn_zone $binary_remote_addr zone=conn:10m;

    server {
        listen 80;
        server_name example.com;

        # Strict limit on login
        location /login {
            limit_req zone=api burst=5 nodelay;
            limit_conn conn 5;
            proxy_pass http://127.0.0.1:8000;
        }

        # Generous global limit
        location / {
            limit_req zone=api burst=20 nodelay;
            proxy_pass http://127.0.0.1:8000;
        }
    }
}
EOF

# Part 2 — YOUR TURN: add a tighter limit on /api/ or /upload
# Hint: add a location /upload with burst=2 and a smaller rate zone.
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
