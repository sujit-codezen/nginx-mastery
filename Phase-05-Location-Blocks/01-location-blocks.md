# Module 5.1 — Location Blocks

🎯 **Learning Objective**
Match incoming URIs with **location** blocks using prefixes, exact matches, and regex, and
predict which block wins when several could match.

---

📖 **Theory**

Inside a `server{}`, `location{}` routes a request by its URI (the path). The match types:

| Syntax | Type | Example matches |
|--------|------|-----------------|
| `location /` | prefix (lowest priority) | everything |
| `location /api/` | prefix | `/api/`, `/api/users` |
| `location = /` | exact | only `/` |
| `location ^~ /images/` | prefix, non-regex break | `/images/...` (stops regex) |
| `location ~ \.php$` | case-sensitive regex | `/index.php` |
| `location ~* \.(jpg\|png)$` | case-insensitive regex | `/IMG.PNG` |

**Priority order (highest → lowest):**
1. `=` exact match (stops here if matched).
2. `^~` prefix match (stops regex check if longest prefix wins).
3. `~` / `~*` regex (first matching regex, in file order).
4. longest prefix match (e.g. `location /api/`).
5. `location /` (the catch-all prefix).

💡 **Analogy**
`location` is a **set of mailboxes** with rules. An exact address (`= /`) gets delivered
first; otherwise Nginx walks the labeled boxes (`^~`, then regex patterns, then the
generic "everything else" box `/`). More specific labels win over vaguer ones.

---

✍️ **Code Example** — every match type in one server:
```nginx
server {
    listen 80;
    server_name example.com;

    location = / {                 # 1. only "/"
        return 200 "home\n";
    }
    location ^~ /static/ {         # 2. prefix, skip regex
        root /var/www/static;
    }
    location ~* \.(jpg|png|gif)$ { # 3. case-insensitive regex
        root /var/www/images;
    }
    location ~ \.php$ {            # 4. case-sensitive regex
        fastcgi_pass 127.0.0.1:9000;
    }
    location /api/ {               # 5. prefix
        proxy_pass http://127.0.0.1:8000;
    }
    location / {                   # 6. catch-all
        try_files $uri $uri/ =404;
    }
}
# Priority: = /  >  ^~ /static/  >  regex (~ / ~*)  >  longest prefix /api/  >  /
```

🧪 **Exercise**
1. For URI `/static/logo.PNG`, which block serves it? (`^~ /static/` — regex is skipped)
2. Run the practice file to generate this server and validate it if Nginx is present.

---

✅ **Check Your Understanding**
1. Which match type wins first? (`=` exact)
2. What does `^~` do differently from a normal prefix? (stops regex evaluation)
3. What is the difference between `~` and `~*`? (case-sensitive vs case-insensitive)
4. Why is `location /` the fallback? (it's the lowest-priority prefix)

📝 **Teacher's Notes**
The single most common confusion: a regex block "stealing" a request meant for a prefix.
Teach `^~` as the escape hatch. Have students trace `/api/users` vs `/API/users` to feel
the `~*` vs `~` difference.

---
⬅️ **Prev:** [4.1 — Server Blocks](./../Phase-04-Server-Blocks/01-server-blocks.md)
➡️ **Next:** [6.1 — Reverse Proxy](./../Phase-06-Reverse-Proxy/01-reverse-proxy.md)
