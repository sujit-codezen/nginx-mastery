#!/usr/bin/env bash
# Practice 30.1 — Troubleshooting
# Objective: generate a "broken-on-purpose" config illustrating common errors + a
#            troubleshooting checklist/command reference into a temp dir and validate
#            if nginx is present (note the expected errors). Never touches system nginx.

# Part 1 (worked example) ------------------------------------------------------
# Create an isolated temp dir for generated files.
TMPDIR=$(mktemp -d)
echo "Working in temp dir: $TMPDIR"

# Write a deliberately broken config showing four common traps.
cat > "$TMPDIR/nginx.conf" <<'EOF'
# Broken-on-purpose config — illustrates common Nginx mistakes
server {
    listen 80;
    server_name broken.example.com;

    # TRAP 1: using root here would double the path -> 404 on /static/
    location /static/ {
        alias /srv/app/static/;
    }

    # TRAP 2: upstream never defined -> 502 Bad Gateway
    location /api/ {
        proxy_pass http://undefined_upstream;
    }

    # TRAP 3: tiny body limit -> 413 on uploads
    client_max_body_size 1k;

    # TRAP 4: denies everything -> 403 Forbidden
    location /admin/ {
        deny all;
    }
}
EOF

# Write a troubleshooting checklist / command reference.
cat > "$TMPDIR/TROUBLESHOOTING.md" <<'EOF'
# Nginx Troubleshooting Checklist

1. Syntax check:      nginx -t
2. View error log:    tail -f /var/log/nginx/error.log
3. Reproduce:         curl -i http://localhost/
4. Isolate:           comment out location blocks one by one
5. Reload (not restart): nginx -s reload

## Status code map
400 bad request        -> check Host / malformed headers
403 forbidden          -> file perms or `deny all`
404 not found          -> root/alias path mismatch
413 payload too large  -> raise client_max_body_size
429 too many requests  -> rate-limit; raise limit_req
502 bad gateway        -> upstream down / bad proxy_pass
503 unavailable        -> upstream overloaded
504 gateway timeout    -> raise proxy_read_timeout

## Other common issues
SSL errors     -> cert expired / wrong server_name / missing chain
Port conflict  -> `lsof -i :80` to find the holder
DNS in proxy   -> hostname resolved at startup; reload to refresh
EOF

# Part 2 (YOUR TURN) -----------------------------------------------------------
# TODO: fix TRAP 2 by defining `upstream undefined_upstream { server 127.0.0.1:8000; }`
#       and re-run. The 502 should disappear.
# Hint: add the upstream block before the server block, then re-run to validate.

# Validate if nginx is available; note that this config is intentionally broken.
if command -v nginx >/dev/null 2>&1; then
    echo "nginx found — validating config (EXPECT errors: 502 upstream, 403, 413):"
    echo "------------------------------------------------------------"
    nginx -t -c "$TMPDIR/nginx.conf" || true
    echo "------------------------------------------------------------"
    echo "Note: errors above are intentional teaching examples."
else
    echo "nginx is NOT installed — here is the generated config:"
    echo "------------------------------------------------------------"
    cat "$TMPDIR/nginx.conf"
    echo "------------------------------------------------------------"
    echo "Install nginx (e.g. 'docker run --rm -p 8080:80 nginx:stable') to validate."
fi

echo "Checklist written to: $TMPDIR/TROUBLESHOOTING.md"
cat "$TMPDIR/TROUBLESHOOTING.md"

# Clean up the temp dir.
rm -rf "$TMPDIR"
echo "Done. Exited cleanly."
exit 0
