#!/usr/bin/env bash
# Practice 22.1 — Docker Integration
# Objective: generate a Dockerfile + compose.yaml (nginx + app on a shared network)
#            into a temp dir and print them. Never touches system nginx.

# Part 1 (worked example) ------------------------------------------------------
# Create an isolated temp dir for generated files.
TMPDIR=$(mktemp -d)
echo "Working in temp dir: $TMPDIR"

# Write a Dockerfile that copies our nginx config into the image.
cat > "$TMPDIR/Dockerfile" <<'EOF'
# Nginx reverse-proxy image for the compose stack
FROM nginx:stable
COPY default.conf /etc/nginx/conf.d/default.conf
EOF

# Write a compose file wiring nginx + app on a shared bridge network.
cat > "$TMPDIR/compose.yaml" <<'EOF'
# Docker Compose: nginx reverse proxy in front of an app container
services:
  nginx:
    build: .
    ports:
      - "80:80"
    volumes:
      - ./default.conf:/etc/nginx/conf.d/default.conf:ro
    depends_on:
      - app
    networks:
      - web
  app:
    image: myapp:latest
    networks:
      - web
networks:
  web:
    driver: bridge
EOF

# Part 2 (YOUR TURN) -----------------------------------------------------------
# TODO: add a healthcheck to the app service so nginx only sees a ready backend.
# Hint: under `app:` add:
#   healthcheck:
#     test: ["CMD", "curl", "-f", "http://localhost:8000/healthz"]
#     interval: 10s
#     retries: 5

# Print the generated files (docker/compose have no nginx -t equivalent here).
echo "Generated Dockerfile:"
echo "------------------------------------------------------------"
cat "$TMPDIR/Dockerfile"
echo "------------------------------------------------------------"
echo "Generated compose.yaml:"
echo "------------------------------------------------------------"
cat "$TMPDIR/compose.yaml"
echo "------------------------------------------------------------"
echo "Tip: run 'docker compose config' to validate the compose file syntax."

# Clean up the temp dir.
rm -rf "$TMPDIR"
echo "Done. Exited cleanly."
exit 0
