# Module 26.1 — Flask Deployment

🎯 **Learning Objective**
Deploy Flask behind Nginx with Gunicorn, serve static files efficiently, set up a secure
reverse proxy, and apply hardening headers.

---

📖 **Theory**

Flask's built-in server is for development only. In production run it under **Gunicorn**:

```bash
gunicorn -w 4 app:app
```

Nginx proxies to Gunicorn and also serves static assets directly. Flask apps that use
`url_for` with `SESSION_COOKIE_SECURE` must see the real scheme, so forward `X-Forwarded-*`.

```nginx
upstream flask {
    server 127.0.0.1:8000;
}
```

**Static files** — Nginx serves them without touching Python:

```nginx
location /static/ {
    alias /srv/app/static/;
    expires 30d;
}
```

**Security headers** to add globally: `X-Content-Type-Options`, `X-Frame-Options`,
`Referrer-Policy`, and (where applicable) a Content-Security-Policy.

💡 **Analogy**

Gunicorn is the chef; Flask is the recipe. Nginx is the waiter who also hands out the
printed menu (static files) himself, and checks IDs at the door (security headers) so
nothing shady gets through.

---

✍️ **Code Example** — Flask reverse proxy:

```nginx
upstream flask {
    server 127.0.0.1:8000;
}

server {
    listen 80;
    server_name app.example.com;

    location /static/ {
        alias /srv/app/static/;
        expires 30d;
        access_log off;
    }

    location / {
        proxy_pass http://flask;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_read_timeout 30s;
    }

    add_header X-Content-Type-Options nosniff;
    add_header X-Frame-Options SAMEORIGIN;
    add_header Referrer-Policy strict-origin-when-cross-origin;
}
```

🧪 **Exercise**
1. Add a 301 redirect from `www.app.example.com` to `app.example.com`.
2. Run the practice file to generate this Flask config and validate it.

---

✅ **Check Your Understanding**
1. Why not use Flask's dev server in production? (single-threaded, insecure)
2. What does serving `/static/` from Nginx save? (Python worker time)
3. Why forward `X-Forwarded-Proto` to Flask? (secure cookies / redirect URLs)
4. Which header stops MIME sniffing? (`X-Content-Type-Options: nosniff`)

📝 **Teacher's Notes**
Remind students to set `app.run()` only under `if __name__ == "__main__"` for dev, and
to never expose Gunicorn's port publicly — only Nginx should be reachable. The
`SAMEORIGIN` vs `DENY` frame option is a good discussion point.

---

⬅️ **Prev:** [25.1 — FastAPI Deployment](./../Phase-25-FastAPI-Deployment/01-fastapi-deployment.md)
➡️ **Next:** [27.1 — Next.js Deployment](./../Phase-27-Nextjs-Deployment/01-nextjs-deployment.md)
