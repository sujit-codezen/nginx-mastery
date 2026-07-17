# Module 24.1 — Django Deployment

🎯 **Learning Objective**
Deploy Django behind Nginx: proxy to Gunicorn (or Uvicorn for ASGI/Channels), serve static
and media files, terminate SSL, and add caching plus security headers.

---

📖 **Theory**

Django should never face the internet directly. Run it under **Gunicorn** (WSGI) or
**Uvicorn** (ASGI, needed for Channels/WebSockets), then let Nginx be the public edge.

```nginx
upstream django {
    server 127.0.0.1:8000;
}
```

**Static & media** — Nginx serves these directly (fast, no Python overhead):

```nginx
location /static/  { alias /srv/app/static/; }
location /media/   { alias /srv/app/media/;  }
```

**Proxy** the rest to Gunicorn, forwarding the standard headers so Django's
`SECURE_PROXY_SSL_HEADER` and `X-Forwarded-*` work. Add `client_max_body_size` for uploads,
`gzip` for responses, and security headers (`X-Content-Type-Options`, `X-Frame-Options`).

💡 **Analogy**

Gunicorn is the kitchen cooking meals; Nginx is the counter that hands finished plates to
guests and also serves the free bread (static files) itself without bothering the kitchen.

---

✍️ **Code Example** — full Django site:

```nginx
upstream django {
    server 127.0.0.1:8000;
}

server {
    listen 443 ssl;
    server_name example.com;

    ssl_certificate     /etc/nginx/ssl/example.com.crt;
    ssl_certificate_key /etc/nginx/ssl/example.com.key;

    client_max_body_size 20m;

    location /static/ {
        alias /srv/app/static/;
        expires 30d;
        access_log off;
    }

    location /media/ {
        alias /srv/app/media/;
        expires 7d;
    }

    location / {
        proxy_pass http://django;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }

    add_header X-Content-Type-Options nosniff;
    add_header X-Frame-Options DENY;
    gzip on;
}
```

🧪 **Exercise**
1. Add a port-80 server that 301-redirects all traffic to HTTPS.
2. Run the practice file to generate this Django config and validate it.

---

✅ **Check Your Understanding**
1. Why serve `/static/` from Nginx, not Django? (speed, no Python overhead)
2. What does `alias` do vs `root`? (maps URL path to exact dir)
3. Why forward `X-Forwarded-Proto`? (Django detects HTTPS correctly)
4. When would you use Uvicorn instead of Gunicorn? (ASGI / WebSockets / Channels)

📝 **Teacher's Notes**
The classic error: using `root` instead of `alias` for `/static/` doubles the path
(`/srv/app/static/static/`). Also remind students to run `collectstatic` so the files
actually exist where Nginx looks.

---

⬅️ **Prev:** [23.1 — Kubernetes Integration](./../Phase-23-Kubernetes-Integration/01-kubernetes-integration.md)
➡️ **Next:** [25.1 — FastAPI Deployment](./../Phase-25-FastAPI-Deployment/01-fastapi-deployment.md)
