#!/usr/bin/env bash
# Practice 23.1 — Kubernetes Integration
# Objective: generate a Kubernetes Ingress manifest (host routing + TLS + nginx
#            annotations) into a temp dir and dry-run it if kubectl is present.
#            Never touches system nginx.

# Part 1 (worked example) ------------------------------------------------------
# Create an isolated temp dir for generated files.
TMPDIR=$(mktemp -d)
echo "Working in temp dir: $TMPDIR"

# Write an Ingress manifest with host routing, TLS, and nginx annotations.
cat > "$TMPDIR/ingress.yaml" <<'EOF'
# Kubernetes Ingress backed by the Nginx Ingress Controller
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: app-ingress
  annotations:
    nginx.ingress.kubernetes.io/ssl-redirect: "true"
    nginx.ingress.kubernetes.io/proxy-read-timeout: "60"
spec:
  ingressClassName: nginx
  tls:
    - hosts:
        - app.example.com
      secretName: app-tls
  rules:
    - host: app.example.com
      http:
        paths:
          - path: /
            pathType: Prefix
            backend:
              service:
                name: web
                port:
                  number: 80
EOF

# Part 2 (YOUR TURN) -----------------------------------------------------------
# TODO: add a second path routing /api/ to Service `api` on port 8080.
# Hint: duplicate the paths entry, change path + backend name/port, then re-run.

# Validate if kubectl is available; otherwise print the manifest with a note.
if command -v kubectl >/dev/null 2>&1; then
    echo "kubectl found — dry-running manifest:"
    kubectl apply --dry-run=client -f "$TMPDIR/ingress.yaml"
else
    echo "kubectl is NOT installed — here is the generated manifest:"
    echo "------------------------------------------------------------"
    cat "$TMPDIR/ingress.yaml"
    echo "------------------------------------------------------------"
    echo "Install kubectl and point it at a cluster to dry-run this Ingress."
fi

# Clean up the temp dir.
rm -rf "$TMPDIR"
echo "Done. Exited cleanly."
exit 0
