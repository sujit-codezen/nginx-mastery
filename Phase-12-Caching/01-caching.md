# Module 12.1 — Caching

🎯 **Learning Objective**
Speed up responses with browser caching and nginx proxy/FastCGI caching, and understand
Cache-Control, ETag, and Last-Modified.

---

📖 **Theory**

**Browser cache**: the client stores responses locally. Control it with headers:
- `Cache-Control: max-age=3600` — how long to reuse without asking.
- `ETag` / `Last-Modified` — validators the browser sends on the next request (`If-None-Match`)
  so the server can reply `304 Not Modified` (cheap).

**Proxy cache**: nginx stores upstream responses on disk and serves them without hitting the
backend. Configure a `proxy_cache_path` (zone + disk), then `proxy_cache` + `proxy_cache_valid`
in a `location`.

**FastCGI cache**: same idea but for PHP/FastCGI backends (`fastcgi_cache`).

**Micro cache**: a very short proxy cache (1–10s) that absorbs repeat hits during traffic
spikes without staleness concerns.

---

💡 **Analogy**
Caching is a librarian photocopying a popular book so the next reader gets a copy instantly
instead of waiting for the original to be fetched from the vault.

---

✍️ **Code Example**

```nginx
# Proxy cache storage
proxy_cache_path /var/cache/nginx levels=1:2 keys_zone=mycache:10m max_size=1g inactive=60m;

server {
    listen 80;
    server_name example.com;

    # Browser caching for static assets
    location /static/ {
        add_header Cache-Control "public, max-age=86400";
        expires 1d;
        root /var/www/html;
    }

    # Proxy caching for dynamic content
    location / {
        proxy_cache mycache;
        proxy_cache_valid 200 10s;
        proxy_pass http://127.0.0.1:8000;
    }
}
```

---

🧪 **Exercise**
1. Add a `proxy_cache_path` and cache 200 responses for 30s on `/api/`.
2. Run `01-caching-practice.sh` to generate and validate a caching config.

---

✅ **Check Your Understanding**
1. What does `Cache-Control: max-age` do on the client side?
2. What is a `304 Not Modified` response?
3. What is the difference between proxy cache and FastCGI cache?
4. Why use a micro cache?
5. What does `inactive=` mean in `proxy_cache_path`?

📝 **Teacher's Notes**
Distinguish "browser cache" (client) from "proxy cache" (server). The gotcha: caching
dynamic, user-specific content — use `Cache-Control: private` or don't cache. Show `X-Cache
HIT/MISS` with `add_header X-Cache $upstream_cache_status`.

---
⬅️ **Prev:** [11.1 — Compression](./../Phase-11-Compression/01-compression.md)
➡️ **Next:** [13.1 — Load Balancing](./../Phase-13-Load-Balancing/01-load-balancing.md)
