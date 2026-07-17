# Module 28.1 — Enterprise Architecture

🎯 **Learning Objective**
Design an Nginx edge for enterprise platforms (CRM, ERP, AI Platform, Sports, Hotel
Booking, E-commerce, Multi-Tenant SaaS, Banking): load balancing, SSL, reverse proxy,
static assets, API routing, and health endpoints.

---

📖 **Theory**

Enterprise Nginx acts as the **single public edge**: it terminates TLS, balances load across
app nodes, routes `/api/` to backends, serves static front-ends, and exposes health checks
for orchestrators. A multi-tenant SaaS adds host or path routing per tenant.

```nginx
upstream api_nodes {
    least_conn;                 # spread load by fewest active connections
    server 10.0.1.11:8000;
    server 10.0.1.12:8000;
    server 10.0.1.13:8000;
}
```

Pattern ingredients:
- **SSL termination** at the edge (one cert, internal traffic plain HTTP).
- **API location** (`/api/`) proxied to the upstream with timeouts + forwarded headers.
- **Static location** (`/`) serving the SPA build directly.
- **Health endpoint** (`/healthz`) for load balancers / k8s probes.
- **Security headers** + `client_max_body_size` for uploads.

💡 **Analogy**

Enterprise Nginx is the airport terminal: one secure entrance (SSL), flight boards routing
passengers to the right gate (API routing), baggage carousels for pre-packed items (static
assets), and a status board (health endpoint) so controllers know which gates are open.

---

✍️ **Code Example** — multi-tenant SaaS edge:

```nginx
upstream api_nodes {
    least_conn;
    server 10.0.1.11:8000;
    server 10.0.1.12:8000;
}

server {
    listen 443 ssl;
    server_name saas.example.com;

    ssl_certificate     /etc/nginx/ssl/saas.crt;
    ssl_certificate_key /etc/nginx/ssl/saas.key;

    client_max_body_size 25m;

    location /healthz {
        return 200 "ok";
    }

    location /static/ {
        alias /srv/saas/static/;
        expires 30d;
        access_log off;
    }

    location /api/ {
        proxy_pass http://api_nodes;
        proxy_http_version 1.1;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_read_timeout 30s;
    }

    location / {
        root /srv/saas/spa;
        try_files $uri $uri/ /index.html;
    }

    add_header X-Content-Type-Options nosniff;
    add_header Strict-Transport-Security "max-age=31536000";
}
```

🧪 **Exercise**
1. Add per-tenant routing: `tenant1.saas.example.com` → a dedicated upstream.
2. Run the practice file to generate this SaaS config and validate it.

---

✅ **Check Your Understanding**
1. Why terminate SSL at the edge? (one cert, simpler internal traffic)
2. What does `least_conn` balance on? (fewest active connections)
3. Why expose `/healthz`? (orchestrator / LB health checks)
4. What does `try_files` do for an SPA? (client-side routing fallback to index.html)

📝 **Teacher's Notes**
Banking/ERP students care about `Strict-Transport-Security` and WAF integration. For
multi-tenant, discuss map-based tenant routing (`map $host $tenant_upstream`). Emphasise
health checks keep broken nodes out of rotation automatically.

---

⬅️ **Prev:** [27.1 — Next.js Deployment](./../Phase-27-Nextjs-Deployment/01-nextjs-deployment.md)
➡️ **Next:** [29.1 — Performance Optimization](./../Phase-29-Performance-Optimization/01-performance-optimization.md)
