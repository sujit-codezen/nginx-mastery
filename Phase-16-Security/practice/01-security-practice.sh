#!/usr/bin/env bash
# =============================================================
# Phase 16 — Security Practice
# Generates a server block with security headers, server_tokens
# off, request body limit, allow/deny, and basic auth into a
# temp dir and validates with nginx -t if available.
# Never modifies the system nginx config. Always exits 0.
# =============================================================

# Part 1 — Worked example: hardened server block
# Create a temp dir for the generated config
WORK=$(mktemp -d)
echo "Working in temp dir: $WORK"

# Write a server block with headers + hardening + access control
cat > "$WORK/nginx.conf" <<'EOF'
# Phase 16 security config (self-contained example)
events {}

http {
    server {
        listen 80;
        server_name example.com;

        server_tokens off;                # hide nginx version
        client_max_body_size 10m;         # limit upload size

        add_header Content-Security-Policy "default-src 'self'" always;
        add_header X-Frame-Options "DENY" always;
        add_header X-Content-Type-Options "nosniff" always;
        add_header Referrer-Policy "no-referrer" always;
        add_header Permissions-Policy "geolocation=()" always;

        # IP allow/deny on admin
        location /admin {
            allow 10.0.0.0/8;
            deny all;
            auth_basic "Restricted";
            auth_basic_user_file /etc/nginx/.htpasswd;
            proxy_pass http://127.0.0.1:8000;
        }

        # Hotlink protection
        location /images/ {
            valid_referers none blocked example.com;
            if ($invalid_referer) { return 403; }
            root /var/www/html;
        }
    }
}
EOF

# Part 2 — YOUR TURN: add a header or tighten an allow/deny rule
# Hint: add X-XSS-Protection or restrict /admin to a single IP.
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
