#!/usr/bin/env bash
# Practice 5.1 — Location Blocks
# Objective: generate a server with several location blocks demonstrating each match
#            type (=, ^~, ~, ~*, prefix) plus a priority comment, into a temp dir.

# Part 1 (worked example) ------------------------------------------------------
# Create an isolated temp directory.
TMPDIR=$(mktemp -d)
echo "Working in temp dir: $TMPDIR"

# Write the location-matching demo config.
cat > "$TMPDIR/nginx.conf" <<'EOF'
# Location matching demo. Priority: = > ^~ > ~/~* > longest prefix > /
events { worker_connections 1024; }

http {
    server {
        listen 80;
        server_name example.com;

        location = / {                  # 1. exact match, wins first
            return 200 "home\n";
        }
        location ^~ /static/ {          # 2. prefix, skips regex check
            root /var/www/static;
        }
        location ~* \.(jpg|png|gif)$ {  # 3. case-insensitive regex
            root /var/www/images;
        }
        location ~ \.php$ {             # 4. case-sensitive regex
            fastcgi_pass 127.0.0.1:9000;
        }
        location /api/ {                # 5. prefix
            proxy_pass http://127.0.0.1:8000;
        }
        location / {                    # 6. catch-all prefix fallback
            try_files $uri $uri/ =404;
        }
    }
}
EOF

# Part 2 (YOUR TURN) -----------------------------------------------------------
# TODO: add `location ^~ /downloads/` and confirm it beats the image regex for that path.
# Hint: place it near the other ^~ block and request /downloads/photo.PNG to test.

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
