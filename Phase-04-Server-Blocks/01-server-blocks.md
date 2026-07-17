# Module 4.1 — Server Blocks

🎯 **Learning Objective**
Use **server blocks** (virtual hosts) to serve multiple domains from one Nginx instance and
understand the `default_server` fallback.

---

📖 **Theory**

A `server{}` block is a **virtual host** — it answers for one or more domain names on a
listening port. Nginx picks the block whose `server_name` matches the request's `Host`
header.

```nginx
server {
    listen 80;
    server_name example.com www.example.com;
    root /var/www/example;
}
```
- **Multiple domains:** list them space-separated.
- **Subdomains:** `server_name api.example.com;`
- **Wildcards:** `server_name *.example.com;` (matches any single-level subdomain) or
  `server_name .example.com;` (matches the domain *and* subdomains).
- **Regex names:** `server_name ~^www\.(?<domain>.+)$;` (capture groups, advanced).

**Default server:** when no `server_name` matches, Nginx uses the block marked
`default_server` on the `listen` directive (or the first block if none is marked):
```nginx
listen 80 default_server;
```

💡 **Analogy**
Server blocks are **apartments in one building** sharing an address (the IP). The doorman
(Nginx) reads the name on each visitor's invitation (`Host` header) and sends them to the
right apartment. The `default_server` is the lobby — where anyone without a named
apartment gets redirected.

---

✍️ **Code Example** — two domains plus a catch-all default:
```nginx
server {
    listen 80 default_server;
    server_name _;                 # never matches a real hostname
    return 444;                    # drop unknown hosts
}

server {
    listen 80;
    server_name example.com www.example.com;
    root /var/www/example;
    index index.html;
}

server {
    listen 80;
    server_name api.example.com;
    root /var/www/api;
    location / { proxy_pass http://127.0.0.1:8000; }
}
```

🧪 **Exercise**
1. Add a third server block for `blog.example.com` serving `/var/www/blog`.
2. Run the practice file to generate these blocks and validate them if Nginx is present.

---

✅ **Check Your Understanding**
1. How does Nginx choose a server block? (matching `server_name` to the `Host` header)
2. What does `default_server` do? (catches requests with no matching `server_name`)
3. What does `*.example.com` match? (any single-level subdomain)
4. Can two server blocks share `listen 80`? (yes — selected by `server_name`)

📝 **Teacher's Notes**
The `_` server_name is a convention meaning "match nothing." Returning `444` is a neat
trick to silently drop scanners. Emphasize: without `default_server`, the *first* block
wins — surprising for beginners.

---
⬅️ **Prev:** [3.1 — Configuration](./../Phase-03-Configuration/01-configuration.md)
➡️ **Next:** [5.1 — Location Blocks](./../Phase-05-Location-Blocks/01-location-blocks.md)
