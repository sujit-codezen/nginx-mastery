# Module 30.1 — Troubleshooting

🎯 **Learning Objective**
Diagnose the most common Nginx errors (400/403/404/413/429/500/502/503/504), SSL and
permission problems, static misconfig, upstream failures, port conflicts, and DNS issues.

---

📖 **Theory**

**Status-code quick map:**

| Code | Meaning | Common cause |
|------|---------|--------------|
| 400 | Bad Request | malformed request / bad `Host` |
| 403 | Forbidden | wrong `root`/file perms, `deny all` |
| 404 | Not Found | wrong `root`/`alias`, missing file |
| 413 | Payload Too Large | `client_max_body_size` too small |
| 429 | Too Many Requests | rate limiting kicked in |
| 500 | Internal Error | bad upstream app response |
| 502 | Bad Gateway | upstream down / wrong `proxy_pass` |
| 503 | Unavailable | upstream overloaded / `max_conns` |
| 504 | Gateway Timeout | `proxy_read_timeout` too low |

**SSL issues:** expired/mismatched cert, missing intermediate chain, wrong `server_name`.
**Permissions:** Nginx worker user can't read the file → 403. Check `user` directive + `chmod`.
**Static misconfig:** `alias` doubling the path (`/static/` + `/static/`).
**Port conflict:** `bind() to 0.0.0.0:80 failed` → another process holds the port.
**DNS:** `proxy_pass http://hostname` failing → Nginx resolves at startup, not per-request.

💡 **Analogy**

Troubleshooting Nginx is like a doctor's triage: the status code is the symptom, the error
log is the patient's chart, and `nginx -t` is the quick vitals check before you prescribe
a fix.

---

✍️ **Code Example** — a "broken-on-purpose" config illustrating common traps:

```nginx
server {
    listen 80;
    server_name broken.example.com;

    # TRAP 1: alias doubles the path -> 404 on /static/
    location /static/ {
        alias /srv/app/static/;   # ok here, but /static/static/ if root used
    }

    # TRAP 2: upstream never defined -> 502 Bad Gateway
    location /api/ {
        proxy_pass http://undefined_upstream;
    }

    # TRAP 3: tiny body limit -> 413 on uploads
    client_max_body_size 1k;

    # TRAP 4: denies everything -> 403
    location /admin/ {
        deny all;
    }
}
```

🧪 **Exercise**
1. Run `nginx -t` first, then check `/var/log/nginx/error.log` for the real cause.
2. Run the practice file to generate a broken config + a troubleshooting checklist.

---

✅ **Check Your Understanding**
1. What does a 502 usually mean vs a 504? (upstream down vs upstream too slow)
2. Why would a 403 appear even though the file exists? (permission / `deny all`)
3. How does `alias` vs `root` cause a 404? (path doubling)
4. Why can a hostname in `proxy_pass` surprise you? (resolved once at startup)

📝 **Teacher's Notes**
Teach the order: `nginx -t` → read error log → reproduce with `curl -i` → isolate the
location block. The error log level can be raised to `debug` temporarily. Remind students
`nginx -s reload` not restart — and that DNS in `proxy_pass` is cached until reload.

---

⬅️ **Prev:** [29.1 — Performance Optimization](./../Phase-29-Performance-Optimization/01-performance-optimization.md)
➡️ **Next:** — (end of roadmap)
