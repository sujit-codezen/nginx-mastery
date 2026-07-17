#!/usr/bin/env bash
# Practice 21.1 — Monitoring
# Objective: generate a stub_status location (allow localhost) + a Prometheus
#            nginx-exporter note into a temp dir and validate if nginx is present.
#            Never touches system nginx.

# Part 1 (worked example) ------------------------------------------------------
# Create an isolated temp dir for generated files.
TMPDIR=$(mktemp -d)
echo "Working in temp dir: $TMPDIR"

# Write a config exposing a protected stub_status endpoint.
cat > "$TMPDIR/nginx.conf" <<'EOF'
# Monitoring: expose nginx stub_status, restricted to localhost
server {
    listen 80;
    server_name _;

    location /nginx_status {
        stub_status;
        allow 127.0.0.1;
        deny all;
    }

    location / {
        proxy_pass http://127.0.0.1:8000;
    }
}
EOF

# Part 2 (YOUR TURN) -----------------------------------------------------------
# TODO: add a `location /healthz { return 200 "ok"; }` block for liveness probes.
# Hint: place it inside the same server block, then re-run to validate.
#
# NOTE: Pair this with the Prometheus nginx-exporter:
#   docker run -p 9113:9113 nginx/nginx-prometheus-exporter:latest \
#     -nginx.scrape-uri=http://<nginx-host>/nginx_status
# Then scrape :9113/metrics from your Prometheus server.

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
