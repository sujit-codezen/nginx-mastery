# Module 10.1 — Redirects

🎯 **Learning Objective**
Redirect traffic correctly: force HTTP→HTTPS, normalize www↔non-www, and understand the
difference between 301, 302, 307, and 308 status codes.

---

📖 **Theory**

A **redirect** tells the browser "the resource moved — go here instead" using a `Location`
header and a 3xx status code. Use a separate `server` block to catch the old traffic.

**HTTP → HTTPS**: a server on port 80 that returns 301 to the HTTPS URL.

**www ↔ non-www**: pick one canonical host. Redirect the other to it (301 = permanent).

**Status codes**:
- `301 Moved Permanently` — cached by browsers, SEO-safe for permanent moves.
- `302 Found` — temporary; browser may re-check the original URL.
- `307 Temporary Redirect` — like 302 but guarantees the method (POST stays POST).
- `308 Permanent Redirect` — like 301 but preserves the method.

Use `return 301 ...;` (no `rewrite` needed) — it is faster and cleaner.

---

💡 **Analogy**
A redirect is the post office stamping your letter "moved, forward to this address."
301 = "they moved forever"; 302/307 = "they're on vacation, try this for now."

---

✍️ **Code Example**

```nginx
# Force all HTTP (port 80) traffic to HTTPS
server {
    listen 80;
    server_name example.com www.example.com;
    return 301 https://example.com$request_uri;
}

# Normalize www -> non-www on HTTPS
server {
    listen 443 ssl;
    server_name www.example.com;
    ssl_certificate     /etc/letsencrypt/live/example.com/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/example.com/privkey.pem;
    return 301 https://example.com$request_uri;
}

# Canonical host
server {
    listen 443 ssl;
    server_name example.com;
    # ... TLS + site config ...
}
```

```bash
# Test a redirect with curl
curl -I http://example.com
```

---

🧪 **Exercise**
1. Write a port-80 server block that 301-redirects everything to `https://example.com`.
2. Run `01-redirects-practice.sh` to generate and validate sample redirect blocks.

---

✅ **Check Your Understanding**
1. When should you use 301 vs 302?
2. Why use `return` instead of `rewrite` for simple redirects?
3. What does `$request_uri` preserve?
4. What is the key difference between 308 and 301?
5. Why redirect www→non-www (or vice versa)?

📝 **Teacher's Notes**
The classic mistake: a redirect loop (HTTPS server redirecting to HTTPS). Keep the redirect
logic in a *separate* server block. Show `curl -I` so students see the 301 + Location header.

---
⬅️ **Prev:** [9.1 — SSL/TLS](./../Phase-09-SSL-TLS/01-ssl-tls.md)
➡️ **Next:** [11.1 — Compression](./../Phase-11-Compression/01-compression.md)
