#!/usr/bin/env bash
# Practice 20.1 — Logging
# Objective: generate a custom log_format + access_log/error_log config into a temp dir
#            and validate if nginx is present. Never touches system nginx.

# Part 1 (worked example) ------------------------------------------------------
# Create an isolated temp dir for generated files.
TMPDIR=$(mktemp -d)
echo "Working in temp dir: $TMPDIR"

# Write a config defining a custom log_format and per-server access/error logs.
cat > "$TMPDIR/nginx.conf" <<'EOF'
# Custom logging: define a format, then use it per server
log_format main '$remote_addr - $time_local "$request" '
                'status=$status rt=$request_time '
                'upstream=$upstream_addr ua="$http_user_agent"';

server {
    listen 80;
    server_name example.com;

    access_log /var/log/nginx/example.access.log main;
    error_log  /var/log/nginx/example.error.log warn;

    location / {
        proxy_pass http://127.0.0.1:8000;
    }
}
EOF

# Part 2 (YOUR TURN) -----------------------------------------------------------
# TODO: add a JSON log_format with `escape=json` and switch access_log to it.
# Hint: wrap fields like '"status":$status' and set access_log ... json; then re-run.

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
