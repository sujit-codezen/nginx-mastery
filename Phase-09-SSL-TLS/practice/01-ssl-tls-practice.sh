#!/usr/bin/env bash
# =============================================================
# Phase 09 — SSL/TLS Practice
# Generates a realistic TLS server block into a temp dir and
# validates it with `nginx -t` if nginx is installed.
# Never modifies the system nginx config. Always exits 0.
# =============================================================

# Part 1 — Worked example: build a TLS server block
# Create a temp directory to hold our generated config
WORK=$(mktemp -d)
echo "Working in temp dir: $WORK"

# Write a complete, runnable nginx config featuring:
#  - listen 443 ssl
#  - ssl_certificate / ssl_certificate_key
#  - modern TLS protocols + cipher suite
#  - HSTS header
#  - OCSP stapling
cat > "$WORK/nginx.conf" <<'EOF'
# Phase 09 TLS server block (self-contained example)
events {}

http {
    server {
        listen 443 ssl;
        server_name example.com www.example.com;

        # Certificate files (Let's Encrypt / Certbot paths)
        ssl_certificate     /etc/letsencrypt/live/example.com/fullchain.pem;
        ssl_certificate_key /etc/letsencrypt/live/example.com/privkey.pem;

        # Only modern, safe protocols and a strong cipher suite
        ssl_protocols TLSv1.2 TLSv1.3;
        ssl_ciphers HIGH:!aNULL:!MD5;

        # HSTS — force HTTPS for 1 year, include subdomains
        add_header Strict-Transport-Security "max-age=31536000; includeSubDomains" always;

        # OCSP stapling — server attaches revocation proof
        ssl_stapling on;
        ssl_stapling_verify on;
        ssl_trusted_certificate /etc/letsencrypt/live/example.com/chain.pem;
        resolver 1.1.1.1 valid=300s;

        location / {
            root /var/www/html;
            index index.html;
        }
    }
}
EOF

# Part 2 — YOUR TURN: tweak the cipher suite or HSTS max-age
# Hint: try changing ssl_ciphers or the max-age value above.
echo "--- Generated nginx.conf ---"
cat "$WORK/nginx.conf"

# Validate only if nginx is installed; otherwise print a friendly note
if command -v nginx >/dev/null 2>&1; then
    echo "--- Validating with nginx -t ---"
    nginx -t -c "$WORK/nginx.conf" || echo "(validation reported issues — check config)"
else
    echo "NOTE: nginx is not installed on this system."
    echo "The config above is ready to drop into /etc/nginx/conf.d/ once nginx is present."
fi

# Clean up the temp dir
rm -rf "$WORK"
exit 0
