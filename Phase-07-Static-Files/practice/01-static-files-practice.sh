#!/usr/bin/env bash
# Practice 7.1 — Static Files
# Objective: generate a static-files server block (root + try_files + expires + gzip)
#            into a temp dir and validate it if nginx is installed.

# Part 1 (worked example) ------------------------------------------------------
# Create an isolated temp directory.
TMPDIR=$(mktemp -d)
echo "Working in temp dir: $TMPDIR"

# Write the static-asset serving config with caching + compression.
cat > "$TMPDIR/nginx.conf" <<'EOF'
# Static files: root, try_files SPA fallback, expires caching, gzip.
events { worker_connections 1024; }

http {
    server {
        listen 80;
        server_name static.example.com;

        root /var/www/static;
        index index.html;

        location / {
            try_files $uri $uri/ /index.html;   # SPA fallback
        }

        location ~* \.(css|js|svg|woff2?)$ {
            expires 30d;
            add_header Cache-Control "public, immutable";
            gzip on;
            gzip_types text/css application/javascript image/svg+xml;
        }

        location ~* \.(jpg|png|pdf|mp4)$ {
            expires 7d;
            add_header Cache-Control "public";
        }
    }
}
EOF

# Part 2 (YOUR TURN) -----------------------------------------------------------
# TODO: change expires 30d to expires max for the font/css block and re-run.
# Hint: `expires max` sends far-future caching — pair with content-hashed filenames.

# Validate if nginx is available; otherwise print the config.
if command -v nginx >/dev/null 2>&1; then
    echo "nginx found — validating: nginx -t -c $TMPDIR/nginx.conf"
    nginx -t -c "$TMPDIR/nginx.conf"
else
    echo "nginx is NOT installed — generated config:"
    echo "------------------------------------------------------------"
    cat "$TMPDIR/nginx.conf"
    echo "------------------------------------------------------------"
    echo "Install nginx to validate (e.g. apt install nginx)."
fi

# Clean up the temp dir.
rm -rf "$TMPDIR"
echo "Done. Exited cleanly."
exit 0
