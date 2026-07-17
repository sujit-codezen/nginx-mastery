# Module 27.1 — Next.js Deployment

🎯 **Learning Objective**
Deploy a Next.js app behind Nginx: proxy the Node server, serve the `/_next/` build assets
efficiently, enable SSR passthrough, and turn on gzip.

---

📖 **Theory**

Next.js can run as a **Node server** (`next start`) or be exported as static. Most apps use
the Node server for SSR/ISR. Run it on port 3000 and proxy with Nginx.

```nginx
upstream nextjs {
    server 127.0.0.1:3000;
}
```

The build output lives under `/_next/static/`. Nginx can serve these hashed, immutable
assets directly for speed and long caching:

```nginx
location /_next/static/ {
    proxy_pass http://nextjs;
    expires 365d;
    add_header Cache-Control "public, immutable";
}
```

For everything else, proxy to Node with `proxy_http_version 1.1` (Next uses keepalive) and
forward `X-Forwarded-*` so redirects and `req.headers` are correct. Enable `gzip` for HTML
and JSON. **Image optimization** (`next/image`) is handled by the Node server, so those
requests must be proxied too.

💡 **Analogy**

The Node server is the chef plating each dish to order (SSR). The `/_next/static/` files are
the pantry staples Nginx grabs instantly without asking the chef. Together, guests get hot
food fast and the pantry never bottlenecks the kitchen.

---

✍️ **Code Example** — Next.js reverse proxy:

```nginx
upstream nextjs {
    server 127.0.0.1:3000;
}

server {
    listen 80;
    server_name site.example.com;

    gzip on;
    gzip_types text/plain application/json text/html;

    location /_next/static/ {
        proxy_pass http://nextjs;
        proxy_http_version 1.1;
        expires 365d;
        add_header Cache-Control "public, immutable";
    }

    location / {
        proxy_pass http://nextjs;
        proxy_http_version 1.1;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_read_timeout 60s;
    }
}
```

🧪 **Exercise**
1. Add a `/healthz` location returning `200 "ok"` for container liveness probes.
2. Run the practice file to generate this Next.js config and validate it.

---

✅ **Check Your Understanding**
1. Why cache `/_next/static/` for a year? (content-hashed, immutable assets)
2. Why `proxy_http_version 1.1` for Next.js? (keepalive / long-polling support)
3. What must be proxied (not cached) for `next/image`? (optimization routes)
4. Why forward `X-Forwarded-Proto`? (correct scheme for redirects/absolute URLs)

📝 **Teacher's Notes**
Common pitfall: caching `/_next/static/` with `immutable` but then wondering why new
deployments still work — the hash in the filename changes, so the URL changes. Also note
`next start` needs the build dir present on the same host as Node.

---

⬅️ **Prev:** [26.1 — Flask Deployment](./../Phase-26-Flask-Deployment/01-flask-deployment.md)
➡️ **Next:** [28.1 — Enterprise Architecture](./../Phase-28-Enterprise-Architecture/01-enterprise-architecture.md)
