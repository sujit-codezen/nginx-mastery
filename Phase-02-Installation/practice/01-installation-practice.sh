#!/usr/bin/env bash
# Practice 2.1 — Installation
# Objective: generate a Dockerfile (nginx:stable + COPY conf) and an install command
#            reference into a temp dir. Prints them (no system changes).

# Part 1 (worked example) ------------------------------------------------------
# Create an isolated temp directory.
TMPDIR=$(mktemp -d)
echo "Working in temp dir: $TMPDIR"

# Generate a portable Dockerfile for Nginx.
cat > "$TMPDIR/Dockerfile" <<'EOF'
# Dockerfile — run Nginx with a custom config.
FROM nginx:stable
COPY nginx.conf /etc/nginx/nginx.conf
COPY conf.d/ /etc/nginx/conf.d/
EXPOSE 80
# The official image already runs nginx in the foreground.
EOF

# Generate an install cheat-sheet for the major platforms.
cat > "$TMPDIR/INSTALL.md" <<'EOF'
# Nginx install reference

## Ubuntu / Debian
sudo apt update && sudo apt install -y nginx
sudo systemctl enable --now nginx

## Rocky Linux / RHEL
sudo dnf install -y nginx
sudo systemctl enable --now nginx

## Docker
docker run --name nginx -p 8080:80 -d nginx:stable

## Kubernetes (Ingress Controller)
helm repo add ingress-nginx https://kubernetes.github.io/ingress-nginx
helm install ingress ingress-nginx/ingress-nginx
EOF

# Part 2 (YOUR TURN) -----------------------------------------------------------
# TODO: add a `docker-compose.yml` here that mounts ./conf.d and publishes port 8080.
# Hint: use `image: nginx:stable` and a `volumes:` bind mount to ./conf.d.

# Print the generated files (nginx validation is not applicable to a Dockerfile).
echo "Generated files in $TMPDIR:"
echo "===== Dockerfile ====="
cat "$TMPDIR/Dockerfile"
echo "===== INSTALL.md ====="
cat "$TMPDIR/INSTALL.md"

# Clean up the temp dir.
rm -rf "$TMPDIR"
echo "Done. Exited cleanly."
exit 0
