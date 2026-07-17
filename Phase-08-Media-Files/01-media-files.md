# Module 8.1 — Media Files

🎯 **Learning Objective**
Serve user uploads (images, documents, videos) with Nginx, and protect private files using
the `internal` directive so only your app can trigger them.

---

📖 **Theory**

Media files are just static files in a dedicated directory (e.g. `/var/www/uploads`). The
key concern is **access control**: you usually don't want `/uploads/private.pdf` openly
browsable. Two patterns:

1. **Public media** — simple `alias` + caching, like static files.
2. **Private/media via app authorization** — the application checks permissions, then
   sends the client to a special `location` marked `internal`. An `internal` location can
   **only** be reached via `internal` redirect (`X-Accel-Redirect` from a backend), never
   by a direct browser request.

```nginx
location /uploads/ {
    alias /var/www/uploads/;
    internal;                 # not directly reachable
}
```
The backend returns `X-Accel-Redirect: /uploads/report.pdf` after auth; Nginx streams the
file efficiently (sendfile) without the app holding the bytes in memory.

**Streaming video** benefits from `mp4` / `hls` modules and `sendfile on;`.

💡 **Analogy**
`internal` locations are a **staff-only back room**. Customers can't wander in, but a
manager (your app) can escort an approved customer there. Nginx does the heavy lifting of
handing over the file while the app just approves the request.

---

✍️ **Code Example** — public + protected media:
```nginx
server {
    listen 80;
    server_name media.example.com;

    # Public, cached media
    location /public/ {
        alias /var/www/uploads/public/;
        expires 7d;
        add_header Cache-Control "public";
    }

    # Private: only reachable via X-Accel-Redirect from the app
    location /protected/ {
        alias /var/www/uploads/protected/;
        internal;                 # blocks direct browser access
    }

    # App decides access, then issues X-Accel-Redirect
    location /download {
        proxy_pass http://127.0.0.1:8000;   # app authorizes + sends header
    }
}
```

🧪 **Exercise**
1. Explain what happens if a browser requests `/protected/secret.pdf` directly (403).
2. Run the practice file to generate this media config and validate it if Nginx is present.

---

✅ **Check Your Understanding**
1. What does `internal` do? (makes a location unreachable except via internal redirect)
2. Which response header triggers an internal redirect? (`X-Accel-Redirect`)
3. Why proxy downloads through the app instead of exposing files? (authorization check)
4. What does `sendfile on` optimize? (kernel-level file transfer, less CPU/memory)

📝 **Teacher's Notes**
Stress: `internal` is defense-in-depth, not a substitute for app auth. A common bug is
forgetting `alias` path trailing slash mismatch → 404s. Show the browser 403 vs the
`X-Accel-Redirect` flow side by side.

---
⬅️ **Prev:** [7.1 — Static Files](./../Phase-07-Static-Files/01-static-files.md)
➡️ **Next:** [9.1 — SSL/TLS](./../Phase-09-SSL-TLS/01-ssl-tls.md)
