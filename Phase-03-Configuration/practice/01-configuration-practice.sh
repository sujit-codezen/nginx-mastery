#!/usr/bin/env bash
# Practice 3.1 — Configuration
# Objective: generate a full skeleton nginx.conf showing each context block
#            (events/http/server/location/upstream/map/geo/stream) into a temp dir
#            and validate it if nginx is installed.

# Part 1 (worked example) ------------------------------------------------------
# Create an isolated temp directory.
TMPDIR=$(mktemp -d)
echo "Working in temp dir: $TMPDIR"

# Write the full-context skeleton config.
cat > "$TMPDIR/nginx.conf" <<'EOF'
# Full context skeleton: events / http(server,location,upstream,map,geo) / stream
user www-data;
worker_processes auto;
error_log /var/log/nginx/error.log;

events {
    worker_connections 1024;
}

http {
    include /etc/nginx/mime.types;

    server {
        listen 80;
        server_name example.com;
        location / {
            return 200 "ok";
        }
    }

    upstream app {
        server 127.0.0.1:8000;
    }

    map $uri $flag {
        default 0;
        ~^/api  1;
    }

    geo $remote_addr $internal {
        default 0;
        127.0.0.1 1;
    }
}

stream {
    server {
        listen 3306;
        proxy_pass 127.0.0.1:3306;
    }
}
EOF

# Part 2 (YOUR TURN) -----------------------------------------------------------
# TODO: add a second `server{}` inside http{} for api.example.com and re-run.
# Hint: copy the existing server block and change server_name + return text.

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
