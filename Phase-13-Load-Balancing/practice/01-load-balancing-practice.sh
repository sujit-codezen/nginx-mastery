#!/usr/bin/env bash
# =============================================================
# Phase 13 — Load Balancing Practice
# Generates upstream blocks with multiple algorithms into a temp
# dir and validates with nginx -t if available.
# Never modifies the system nginx config. Always exits 0.
# =============================================================

# Part 1 — Worked example: upstreams with several algorithms
# Create a temp dir for the generated config
WORK=$(mktemp -d)
echo "Working in temp dir: $WORK"

# Write upstream blocks: round-robin+weighted, least_conn, ip_hash
cat > "$WORK/nginx.conf" <<'EOF'
# Phase 13 load balancing config (self-contained example)
events {}

http {
    # Weighted round-robin
    upstream backend {
        server 10.0.0.1:8000 weight=3;
        server 10.0.0.2:8000;
        least_conn;
    }

    # Sticky per-client-IP
    upstream sessions {
        ip_hash;
        server 10.0.0.3:8000;
        server 10.0.0.4:8000;
    }

    server {
        listen 80;
        location / { proxy_pass http://backend; }
        location /cart { proxy_pass http://sessions; }
    }
}
EOF

# Part 2 — YOUR TURN: add a hash-based upstream or adjust weights
# Hint: add `hash $request_uri consistent;` to an upstream group.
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
