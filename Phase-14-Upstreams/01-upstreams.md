# Module 14.1 — Upstreams

🎯 **Learning Objective**
Configure `upstream` blocks for multiple app backends (Django/FastAPI/Node), tune
connection behavior with keepalive, fail_timeout, max_fails, and use backup servers.

---

📖 **Theory**

An **upstream** is nginx's named group of backend servers. Beyond algorithms (Phase 13), you
control *reliability* and *efficiency* per server:

- `keepalive N` — reuse TCP connections to backends (set in `upstream`, and
  `proxy_http_version 1.1; proxy_set_header Connection "";` in the location).
- `max_fails=N fail_timeout=30s` — mark a server down after N failed attempts within the
  window (passive health check).
- `backup` — only used when all primary servers are unavailable (note: not compatible with
  `ip_hash`/`least_conn` in all versions).
- `down` — permanently take a server out of rotation (handy for maintenance).

You can mix backends: a Django app on :8000, a FastAPI service on :9000, a Node API on :3000.

---

💡 **Analogy**
Defining upstreams is like programming a delivery dispatcher's contact list — with notes like
"only call this one if the others are closed" (backup) and "hang up and retry if they don't
answer twice" (max_fails).

---

✍️ **Code Example**

```nginx
upstream app_pool {
    server 127.0.0.1:8000 max_fails=3 fail_timeout=30s;   # Django
    server 127.0.0.1:9000 max_fails=3 fail_timeout=30s;   # FastAPI
    server 127.0.0.1:3000 backup;                         # Node standby
    keepalive 32;
}

server {
    listen 80;
    location / {
        proxy_http_version 1.1;
        proxy_set_header Connection "";
        proxy_pass http://app_pool;
    }
}
```

---

🧪 **Exercise**
1. Add a `backup` server and `keepalive` to an upstream of two app backends.
2. Run `01-upstreams-practice.sh` to generate and validate the config.

---

✅ **Check Your Understanding**
1. Why set `keepalive` on an upstream?
2. What do `max_fails` and `fail_timeout` accomplish together?
3. When is a `backup` server used?
4. Why set `proxy_set_header Connection ""` with keepalive?
5. Can you combine `ip_hash` with `backup`?

📝 **Teacher's Notes**
Students forget `proxy_http_version 1.1` when using keepalive — without it connections close
each request. Explain `backup` ≠ load-balanced; it's failover only. Mention `down` for drains.

---
⬅️ **Prev:** [13.1 — Load Balancing](./../Phase-13-Load-Balancing/01-load-balancing.md)
➡️ **Next:** [15.1 — Rate Limiting](./../Phase-15-Rate-Limiting/01-rate-limiting.md)
