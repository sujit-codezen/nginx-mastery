# Module 15.1 — Rate Limiting

🎯 **Learning Objective**
Protect login, API, auth, and upload endpoints from abuse using `limit_req` and `limit_conn`.

---

📖 **Theory**

**Rate limiting** caps how often a client may hit your server — defending against brute-force
logins, API scraping, and accidental spikes.

**Request rate** (`limit_req`):
- Define a shared memory zone with `limit_req_zone $binary_remote_addr zone=NAME:10m rate=10r/s;`
- Apply with `limit_req zone=NAME burst=20 nodelay;` in a `location`.
- `burst` allows short queues; `nodelay` serves them immediately.

**Connection rate** (`limit_conn`):
- `limit_conn_zone $binary_remote_addr zone=conn:10m;`
- `limit_conn conn 10;` caps simultaneous connections per client.

Use stricter limits on `/login`, `/api`, `/upload`. Return `429 Too Many Requests` when
exceeded. Apply a generous limit globally, tight limits on sensitive paths.

---

💡 **Analogy**
Rate limiting is a bouncer at a club: the general line moves freely, but the VIP door (login)
only lets a few people through per second to stop a stampede.

---

✍️ **Code Example**

```nginx
# 10 requests/sec per IP, 10MB zone
limit_req_zone $binary_remote_addr zone=api:10m rate=10r/s;
limit_conn_zone $binary_remote_addr zone=conn:10m;

server {
    listen 80;

    # Strict limit on login
    location /login {
        limit_req zone=api burst=5 nodelay;
        limit_conn conn 5;
        proxy_pass http://app_pool;
    }

    # Generous global limit
    location / {
        limit_req zone=api burst=20 nodelay;
        proxy_pass http://app_pool;
    }
}
```

---

🧪 **Exercise**
1. Create a `limit_req_zone` at 5r/s and apply a tight burst on `/api/`.
2. Run `01-rate-limiting-practice.sh` to generate and validate the config.

---

✅ **Check Your Understanding**
1. What key does `$binary_remote_addr` limit by?
2. What does `burst` do, and what does `nodelay` change?
3. When would you use `limit_conn` instead of `limit_req`?
4. What HTTP status is returned when a limit is exceeded?
5. Why tighten limits on `/login` specifically?

📝 **Teacher's Notes**
Explain `$binary_remote_addr` vs `$remote_addr` (smaller, IPv6-safe). The trap: too-small
`rate` breaks legit traffic — start generous, tighten via logs. Show `limit_req_status 429`.

---
⬅️ **Prev:** [14.1 — Upstreams](./../Phase-14-Upstreams/01-upstreams.md)
➡️ **Next:** [16.1 — Security](./../Phase-16-Security/01-security.md)
