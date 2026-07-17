# Module 7.1 — Static Files

🎯 **Learning Objective**
Serve static assets (CSS, JS, images, fonts, PDFs, video) efficiently with `root`/`alias`,
`try_files`, `expires` caching, and Gzip/Brotli compression.

---

📖 **Theory**

Nginx is *blazingly fast* at serving files from disk. Two directives map URIs to files:

- **`root /path`** → file = `root` + URI. `location /assets/ { root /var/www; }` serves
  `/var/www/assets/logo.png` for `/assets/logo.png`.
- **`alias /path`** → file = `alias` + (URI minus the location prefix). Use when the URL
  prefix differs from the directory.

**`try_files`** tries each item in order, falling back to the last (often `@named` or `=404`):
```nginx
try_files $uri $uri/ /index.html;   # SPA fallback to index.html
```

**Caching** — tell browsers to cache assets:
```nginx
expires 30d;
add_header Cache-Control "public, immutable";
```

**Compression** (set in `http{}` or `server{}`):
```nginx
gzip on;
gzip_types text/css application/javascript image/svg+xml;
brotli on;   # if module compiled in
```

💡 **Analogy**
Serving static files is the **cafeteria tray pass**: Nginx grabs the pre-made tray (file)
and hands it over instantly. No cooking (no app logic) means it's fast and cheap. Caching
is like telling the customer "keep this tray for a month" so they don't requeue.

---

✍️ **Code Example** — static asset server with caching + compression:
```nginx
server {
    listen 80;
    server_name static.example.com;

    root /var/www/static;
    index index.html;

    location / {
        try_files $uri $uri/ /index.html;   # SPA fallback
    }

    location ~* \.(css|js|svg|woff2?)$ {
        expires 30d;
        add_header Cache-Control "public, immutable";
        gzip on;
        gzip_types text/css application/javascript image/svg+xml;
    }

    location ~* \.(jpg|png|pdf|mp4)$ {
        expires 7d;
        add_header Cache-Control "public";
    }
}
```

🧪 **Exercise**
1. Change `expires 30d` to `expires max` for fonts and explain the trade-off.
2. Run the practice file to generate this config and validate it if Nginx is present.

---

✅ **Check Your Understanding**
1. What is the difference between `root` and `alias`? (root appends full URI; alias strips prefix)
2. What does `try_files $uri $uri/ /index.html` do? (tries file, dir, then SPA fallback)
3. Why set `expires` on assets? (browser caching → fewer requests)
4. When would you *not* want long caching? (files that change frequently without renamed URLs)

📝 **Teacher's Notes**
The `alias` + `try_files` combo is buggy in old Nginx — prefer `root` where possible. The
SPA fallback (`/index.html`) is the #1 thing前端 learners need. Mention content hashing
(`app.ab12cd.js`) as the clean solution to cache busting.

---
⬅️ **Prev:** [6.1 — Reverse Proxy](./../Phase-06-Reverse-Proxy/01-reverse-proxy.md)
➡️ **Next:** [8.1 — Media Files](./../Phase-08-Media-Files/01-media-files.md)
