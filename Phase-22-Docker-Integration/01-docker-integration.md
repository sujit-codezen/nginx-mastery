# Module 22.1 — Docker Integration

🎯 **Learning Objective**
Run Nginx inside Docker as a reverse proxy in front of application containers using
Docker Compose, custom networks, and a mounted config.

---

📖 **Theory**

In a containerized stack, Nginx is just another container that listens on port 80/443 and
forwards traffic to other services by their **container name** (Docker's internal DNS
resolves `http://app:8000`).

A minimal **Dockerfile** for a config-only Nginx image:

```dockerfile
FROM nginx:stable
COPY nginx.conf /etc/nginx/conf.d/default.conf
```

**Docker Compose** wires the pieces together on a shared network:

```yaml
services:
  nginx:
    build: .
    ports: ["80:80"]
    depends_on: [app]
    networks: [web]
  app:
    image: myapp:latest
    networks: [web]
networks:
  web:
```

Key points:
- `depends_on` only controls start order, not readiness — use healthchecks for that.
- Containers reach each other by service name on the `web` network.
- Mount the config as a volume in dev to avoid rebuilding on every change.

💡 **Analogy**

Docker Compose is a small office building. Each container is a department with an internal
extension number. Nginx is the front-desk phone that routes outside calls to the right
extension — but only departments plugged into the same building phone system are reachable.

---

✍️ **Code Example** — compose with nginx + app:

```yaml
services:
  nginx:
    image: nginx:stable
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
```

🧪 **Exercise**
1. Add a `healthcheck` to the `app` service so Nginx only gets a ready backend.
2. Run the practice file to generate the Dockerfile + compose.yaml and inspect them.

---

✅ **Check Your Understanding**
1. How does Nginx reach the app container? (service name on the shared network)
2. What does `depends_on` guarantee — and what does it NOT? (start order, not readiness)
3. Why mount the config as a volume in dev? (avoid rebuilding the image)
4. What Docker network driver is used by default here? (bridge)

📝 **Teacher's Notes**
The "it works on my machine" trap: students forget the config must reference the
*service name* (`app`), not `localhost`. Inside a container, `localhost` is the container
itself. Hammer that distinction.

---

⬅️ **Prev:** [21.1 — Monitoring](./../Phase-21-Monitoring/01-monitoring.md)
➡️ **Next:** [23.1 — Kubernetes Integration](./../Phase-23-Kubernetes-Integration/01-kubernetes-integration.md)
