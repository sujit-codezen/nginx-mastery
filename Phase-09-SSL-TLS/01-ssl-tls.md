# Module 9.1 — SSL/TLS & HTTPS

🎯 **Learning Objective**
Serve your site over HTTPS using SSL/TLS, obtain free certificates with Let's Encrypt/Certbot,
harden the TLS configuration, and set up automatic renewal.

---

📖 **Theory**

HTTPS is HTTP wrapped in **TLS** (Transport Layer Security). A browser and your server
negotiate an encrypted channel using a **certificate** that proves the server's identity.

**Certificates**: You need a public certificate (`ssl_certificate`) and its private key
(`ssl_certificate_key`). Let's Encrypt issues free, trusted certificates via the
**Certbot** client, which can also write the nginx config for you.

**Protocols & ciphers**: Disable old, broken protocols (SSLv3, TLS 1.0/1.1). Use TLS 1.2+
and a modern cipher suite. nginx picks the cipher based on `ssl_ciphers`.

**HSTS** (`Strict-Transport-Security`): tells browsers "only talk to me over HTTPS for
the next N seconds" — preventing downgrade attacks.

**OCSP stapling**: instead of the browser contacting the CA to check revocation, the server
attaches a signed "still valid" response to the TLS handshake, speeding up connections.

**Auto renewal**: Certbot installs a cron/systemd timer that runs `certbot renew` twice
daily; nginx must be reloaded after renewal.

---

💡 **Analogy**
A TLS certificate is like a passport for your server, signed by a trusted government
(Let's Encrypt). HSTS is a sticky note on the browser's fridge: "always use the passport
lane, no exceptions."

---

✍️ **Code Example**

```nginx
# /etc/nginx/conf.d/example.conf
server {
    listen 443 ssl;
    server_name example.com www.example.com;

    # Certificate files (from Certbot / Let's Encrypt)
    ssl_certificate     /etc/letsencrypt/live/example.com/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/example.com/privkey.pem;

    # Only modern, safe protocols
    ssl_protocols TLSv1.2 TLSv1.3;
    ssl_ciphers HIGH:!aNULL:!MD5;

    # HSTS — force HTTPS for 1 year
    add_header Strict-Transport-Security "max-age=31536000; includeSubDomains" always;

    # OCSP stapling
    ssl_stapling on;
    ssl_stapling_verify on;
    ssl_trusted_certificate /etc/letsencrypt/live/example.com/chain.pem;
    resolver 1.1.1.1 valid=300s;

    location / {
        root /var/www/html;
        index index.html;
    }
}
```

```bash
# Obtain a certificate + auto-config with Certbot
sudo certbot --nginx -d example.com -d www.example.com
# Renew manually (normally automatic)
sudo certbot renew --dry-run
```

---

🧪 **Exercise**
1. Write a TLS server block for `mysite.test` listening on 443 ssl with HSTS and OCSP stapling.
2. Run `01-ssl-tls-practice.sh` to generate and validate a sample config in a temp dir.

---

✅ **Check Your Understanding**
1. What is the difference between `ssl_certificate` and `ssl_certificate_key`?
2. Why should you disable TLS 1.0/1.1?
3. What does the HSTS header protect against?
4. How does OCSP stapling make connections faster?
5. How often does Certbot attempt renewal by default?

📝 **Teacher's Notes**
Beginners confuse "encryption" with "authentication". Stress that the certificate proves
*identity*, the cipher provides *encryption*. Show `openssl s_client -connect` to peek at a
real cert. Mention port 443 = HTTPS.

---
⬅️ **Prev:** [8.1 — Media Files](./../Phase-08-Media-Files/01-media-files.md)
➡️ **Next:** [10.1 — Redirects](./../Phase-10-Redirects/01-redirects.md)
