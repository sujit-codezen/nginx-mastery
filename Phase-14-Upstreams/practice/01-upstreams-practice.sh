#!/usr/bin/env bash
# =============================================================
# Phase 14 — Upstreams Practice
# Generates an upstream with several backends + keepalive +
# backup server into a temp dir and validates with nginx -t.
# Never modifies the system nginx config. Always exits 0.
# =============================================================

# Part 1 — Worked example: multi-backend upstream with keepalive
# Create a temp dir for the generated config
WORK=$(mktemp -d)
echo "Working in temp dir: $WORK"

# Write an upstream with Django/FastAPI/Node + keepalive + backup
cat > "$WORK/nginx.conf" <<'EOF'
# Phase 14 upstreams config (self-contained example)
events {}

http {
    upstream app_pool {
        server 127.0.0.1:8000 max_fails=3 fail_timeout=30s;  # Django
        server 127.0.0.1:9000 max_fails=3 fail_timeout=30s;  # FastAPI
        server 127.0.0.1:3000 backup;                        # Node standby
        keepalive 32;
    }

    server {
        listen 80;
        location / {
            proxy_http_version 1.1;
            proxy_set_header Connection "";
            proxy_pass http://app_pool;
        }
    }
}
EOF

# Part 2 — YOUR TURN: add another backend or mark one `down`
# Hint: add `server 127.0.0.1:7000 down;` to take it out of rotation.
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
