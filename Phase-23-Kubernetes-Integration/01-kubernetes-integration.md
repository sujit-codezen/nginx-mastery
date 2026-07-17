# Module 23.1 — Kubernetes Integration

🎯 **Learning Objective**
Use the Nginx Ingress Controller to route external traffic into a Kubernetes cluster with
host-based routing, TLS, and ingress annotations.

---

📖 **Theory**

In Kubernetes, pods come and go and get random IPs. An **Ingress** is a declarative rule that
says "send host `api.example.com` to Service `api`." The **Nginx Ingress Controller** is the
pod that reads those rules and configures a real Nginx for you.

A minimal Ingress manifest:

```yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: example-ingress
  annotations:
    nginx.ingress.kubernetes.io/rewrite-target: /
spec:
  ingressClassName: nginx
  rules:
    - host: api.example.com
      http:
        paths:
          - path: /
            pathType: Prefix
            backend:
              service:
                name: api
                port:
                  number: 80
```

**TLS** is added under `spec.tls`, referencing a Kubernetes `Secret` containing the cert.
**Annotations** tune behaviour: `ssl-redirect`, `client-max-body-size`, `proxy-read-timeout`,
etc. The controller converts each into the right Nginx directive.

💡 **Analogy**

The Ingress Controller is the building's receptionist who reads the visitor logbook (the
Ingress rules) and directs each guest to the correct office (Service). When a new office
opens, you just update the logbook — the receptionist adapts automatically.

---

✍️ **Code Example** — host routing + TLS + annotations:

```yaml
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
```

🧪 **Exercise**
1. Add a second `path` routing `/api/` to a different Service on port 8080.
2. Run the practice file to generate the manifest and dry-run it if `kubectl` is present.

---

✅ **Check Your Understanding**
1. What problem does an Ingress solve in Kubernetes? (stable external routing to pods)
2. What reads the Ingress rules and configures Nginx? (Nginx Ingress Controller)
3. Where does the TLS certificate live? (a Kubernetes Secret)
4. What do `nginx.ingress.kubernetes.io/*` annotations become? (Nginx directives)

📝 **Teacher's Notes**
Clarify Ingress != load balancer: the controller pod still needs a Service of type
LoadBalancer or a cloud LB in front. Also warn that `pathType` matters — `Prefix` vs
`Exact` changes matching.

---

⬅️ **Prev:** [22.1 — Docker Integration](./../Phase-22-Docker-Integration/01-docker-integration.md)
➡️ **Next:** [24.1 — Django Deployment](./../Phase-24-Django-Deployment/01-django-deployment.md)
