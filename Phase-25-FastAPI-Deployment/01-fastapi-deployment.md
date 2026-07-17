# Module 25.1 — FastAPI Deployment

🎯 **Learning Objective**
Put FastAPI behind Nginx: proxy to Uvicorn (or Gunicorn+Uvicorn workers), set sane
timeouts, enable gzip compression, and cache where it helps.

---

📖 **Theory**

FastAPI is ASGI, so run it with **Uvicorn**. For production concurrency, wrap it with
**Gunicorn using Uvicorn workers**:

```bash
gunicorn -k uvicorn.workers.UvicornWorker -w 4 main:app
```

Nginx sits in front, terminating TLS and proxying to the Uvicorn port (commonly 8000).

```nginx
upstream fastapi {
    server 127.0.0.1:8000;
}
```

**Tuning for APIs:**
- `proxy_read_timeout` / `proxy_connect_timeout` — fail fast on a stuck backend.
- `gzip on;` — compress JSON payloads.
- Optional `proxy_cache` for read-heavy GET endpoints.

Because FastAPI is async, keep `proxy_http_version 1.1` and don't disable keepalive
unnecessarily. Forward `X-Forwarded-*` so the app logs the real client IP.

💡 **Analogy**

Uvicorn is a fleet of speedy couriers; Gunicorn is the dispatcher hiring four of them.
Nginx is the front gate that checks packages (TLS), labels them with the sender's address
(forwarded headers), and hands them to the right courier.

---

✍️ **Code Example** — FastAPI reverse proxy:

```nginx
upstream fastapi {
    server 127.0.0.1:8000;
}

server {
    listen 80;
    server_name api.example.com;

    gzip on;
    gzip_types application/json;

    location / {
        proxy_pass http://fastapi;
        proxy_http_version 1.1;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_connect_timeout 5s;
        proxy_read_timeout 30s;
    }
}
```

🧪 **Exercise**
1. Add a `location /static/` that serves generated OpenAPI docs/assets if you host them.
2. Run the practice file to generate this FastAPI config and validate it.

---

✅ **Check Your Understanding**
1. Why use Gunicorn with Uvicorn workers? (multi-process concurrency for ASGI)
2. Which timeout fails fast on a stuck backend? (`proxy_read_timeout`)
3. Why enable `gzip` for an API? (compress JSON responses)
4. What header lets FastAPI see the real client IP? (`X-Forwarded-For`)

📝 **Teacher's Notes**
Students often run a single Uvicorn worker and wonder why it's slow under load. Explain the
`-w 4` worker count rule of thumb (2×CPU+1). Also mention `X-Forwarded-Proto` so OAuth
redirects use https.

---

⬅️ **Prev:** [24.1 — Django Deployment](./../Phase-24-Django-Deployment/01-django-deployment.md)
➡️ **Next:** [26.1 — Flask Deployment](./../Phase-26-Flask-Deployment/01-flask-deployment.md)
