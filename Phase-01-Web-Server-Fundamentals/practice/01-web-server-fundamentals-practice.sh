#!/usr/bin/env bash
# Practice 1.1 — Web Server Fundamentals
# Objective: generate a minimal nginx.conf (events + http + server) into a temp dir
#            and validate it if nginx is installed. Never touches system nginx.

# Part 1 (worked example) ------------------------------------------------------
# Create an isolated temp directory for our generated files.
TMPDIR=$(mktemp -d)
echo "Working in temp dir: $TMPDIR"

# Write the minimal config (worker + events + http + server returning text).
cat > "$TMPDIR/nginx.conf" <<'EOF'
# Minimal valid nginx.conf demonstrating event-driven fundamentals.
worker_processes auto;

events {
    worker_connections 1024;
}

http {
    server {
        listen 80;
        server_name _;
        location / {
            return 200 "Hello from Nginx!\n";
        }
    }
}
EOF

# Part 2 (YOUR TURN) -----------------------------------------------------------
# TODO: add a second worker_connections value or a second server block and re-run.
# Hint: try `worker_connections 2048;` and observe the effect on capacity math.

# Validate if nginx is available; otherwise just show the config.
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
