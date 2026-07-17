#!/usr/bin/env bash
# =============================================================
# Phase 17 — Authentication Practice
# Generates a config using basic auth (auth_basic) and forwards
# auth headers to a backend into a temp dir; validates with
# nginx -t if available. Never modifies system nginx. Exit 0.
# =============================================================

# Part 1 — Worked example: basic auth + header forwarding
# Create a temp dir for the generated config
WORK=$(mktemp -d)
echo "Working in temp dir: $WORK"

# Write a TLS server block gating /admin with basic auth + X-User
cat > "$WORK/nginx.conf" <<'EOF'
# Phase 17 authentication config (self-contained example)
events {}

http {
    server {
        listen 443 ssl;
        server_name example.com;

        ssl_certificate     /etc/letsencrypt/live/example.com/fullchain.pem;
        ssl_certificate_key /etc/letsencrypt/live/example.com/privkey.pem;

        # Basic-auth gated admin area
        location /admin {
            auth_basic "Restricted";
            auth_basic_user_file /etc/nginx/.htpasswd;

            # Forward the authenticated username to the backend
            proxy_set_header X-User $remote_user;
            proxy_pass http://127.0.0.1:8000;
        }

        # Forward bearer token through to the API
        location /api {
            proxy_set_header Authorization $http_authorization;
            proxy_pass http://127.0.0.1:8000;
        }
    }
}
EOF

# Part 2 — YOUR TURN: add a second protected location or change realm
# Hint: add location /private with its own auth_basic_user_file.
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
