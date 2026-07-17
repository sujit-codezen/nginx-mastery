# Module 16.1 — Security Headers & Hardening

🎯 **Learning Objective**
Harden your nginx server with security headers, hide the version, limit request size, and
apply basic auth, IP allow/deny, and hotlink protection.

---

📖 **Theory**

**Security headers** tell the browser to enforce protections:
- `Content-Security-Policy` — what sources scripts/styles may load (XSS defense).
- `X-Frame-Options: DENY` — block clickjacking (or CSP `frame-ancestors`).
- `X-Content-Type-Options: nosniff` — stop MIME sniffing.
- `Referrer-Policy` — control what referrer info leaves your site.
- `Permissions-Policy` — disable powerful browser features (camera, geolocation).

**Hide version**: `server_tokens off;` stops nginx from leaking its version in errors/headers.

**Request size**: `client_max_body_size 10m;` blocks huge uploads (DoS protection).

**Access control**: `allow`/`deny` by IP; `auth_basic` for password-gated areas (next phase).

**Hotlink protection**: reject requests for images when the `Referer` is an external site.

---

💡 **Analogy**
Security headers are the warning labels and locks on a building: "no unauthorized entry,"
"don't tamper with the wiring," and a doorman checking IDs at sensitive doors.

---

✍️ **Code Example**

```nginx
server {
    listen 80;
    server_name example.com;

    server_tokens off;                       # hide nginx version
    client_max_body_size 10m;                # limit upload size

    add_header Content-Security-Policy "default-src 'self'" always;
    add_header X-Frame-Options "DENY" always;
    add_header X-Content-Type-Options "nosniff" always;
    add_header Referrer-Policy "no-referrer" always;
    add_header Permissions-Policy "geolocation=()" always;

    # IP allow/deny on an admin area
    location /admin {
        allow 10.0.0.0/8;
        deny all;
        proxy_pass http://app_pool;
    }

    # Hotlink protection
    location /images/ {
        valid_referers none blocked example.com;
        if ($invalid_referer) { return 403; }
        root /var/www/html;
    }
}
```

---

🧪 **Exercise**
1. Add all five security headers and `server_tokens off` to a server block.
2. Run `01-security-practice.sh` to generate and validate the config.

---

✅ **Check Your Understanding**
1. What does `server_tokens off` prevent?
2. What attack does `X-Frame-Options` mitigate?
3. Why set `client_max_body_size`?
4. How does `deny all` after `allow 10.0.0.0/8` work?
5. What is hotlink protection for?

📝 **Teacher's Notes**
Headers must use `always` or they drop on error responses. CSP is the hardest — start with
`default-src 'self'` and expand. Note `if` is OK here (referer check) but warn about `if` in
general (the "if is evil" caveat applies to rewrites).

---
⬅️ **Prev:** [15.1 — Rate Limiting](./../Phase-15-Rate-Limiting/01-rate-limiting.md)
➡️ **Next:** [17.1 — Authentication](./../Phase-17-Authentication/01-authentication.md)
