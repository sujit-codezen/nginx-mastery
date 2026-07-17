#!/usr/bin/env bash
# Practice 19.1 — HTTP/2 & HTTP/3
# Objective: generate a server block with http2 on + a (commented) listen 443 quic
#            into a temp dir and validate if nginx is present. Never touches system nginx.

# Part 1 (worked example) ------------------------------------------------------
# Create an isolated temp dir for generated files.
TMPDIR=$(mktemp -d)
echo "Working in temp dir: $TMPDIR"

# Write an HTTP/2 + HTTP/3 (QUIC) server block. The quic listener is left commented
# because most stock OS nginx builds do not support it; uncomment on a QUIC build.
cat > "$TMPDIR/nginx.conf" <<'EOF'
# HTTP/2 + HTTP/3 (QUIC) server block
server {
    # HTTP/2 over TLS
    listen 443 ssl;
    http2 on;

    # HTTP/3 (QUIC) over UDP — uncomment ONLY on a QUIC-capable nginx build
    # listen 443 quic reuseport;
    # http3 on;

    server_name example.com;

    ssl_certificate     /etc/nginx/ssl/example.com.crt;
    ssl_certificate_key /etc/nginx/ssl/example.com.key;

    # Advertise HTTP/3 to browsers
    add_header Alt-Svc 'h3=":443"; ma=86400';

    location / {
        root /var/www/html;
        index index.html;
    }
}
EOF

# Part 2 (YOUR TURN) -----------------------------------------------------------
# TODO: add a port-80 server that returns 301 to https://$host$request_uri.
# Hint: use `return 301 https://$host$request_uri;` then re-run to validate.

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
