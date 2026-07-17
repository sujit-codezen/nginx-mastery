# Module 6.1 — Reverse Proxy

🎯 **Learning Objective**
Put Nginx in front of an application server (Django, FastAPI, Node, a SPA) and forward
requests with the correct headers and timeouts.

---

📖 **Theory**

A **reverse proxy** receives client requests and forwards them to a backend "upstream,"
then relays the response. This hides the backend, enables TLS termination, and allows
load balancing.

```nginx
location / {
    proxy_pass http://127.0.0.1:8000;   # where to forward
}
```

**Essential headers** — without these, the backend sees Nginx's view, not the client's:
```nginx
proxy_set_header Host $host;
proxy_set_header X-Real-IP $remote_addr;
proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
proxy_set_header X-Forwarded-Proto $scheme;
```

**Common tuning directives:**
- `proxy_redirect` — rewrite `Location` headers from the backend.
- `proxy_buffering on|off` — buffer responses (off for streaming/WebSocket).
- `proxy_read_timeout` / `proxy_connect_timeout` — break stuck connections.

**WebSocket** needs header upgrades:
```nginx
proxy_set_header Upgrade $http_upgrade;
proxy_set_header Connection "upgrade";
```

💡 **Analogy**
The reverse proxy is a **concierge with a walkie-talkie**: the guest (browser) talks only
to the concierge, who radios the kitchen (backend), gets the order, and hands it back. The
kitchen never meets the guest directly — safer and cleaner.

---

✍️ **Code Example** — proxy a FastAPI/Node backend plus a WebSocket route:
```nginx
upstream backend {
    server 127.0.0.1:8000;
    server 127.0.0.1:8001;          # second node for balance
}

server {
    listen 80;
    server_name api.example.com;

    location / {
        proxy_pass http://backend;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_read_timeout 60s;
        proxy_connect_timeout 5s;
    }

    location /ws/ {
        proxy_pass http://backend;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_buffering off;
    }
}
```

🧪 **Exercise**
1. Add `proxy_redirect http://backend/ /;` so backend redirects are rewritten.
2. Run the practice file to generate this proxy config and validate it if Nginx is present.

---

✅ **Check Your Understanding**
1. What does `proxy_pass` do? (forwards the request to the upstream)
2. Why set `X-Forwarded-For`? (preserve the original client IP chain)
3. What breaks if WebSocket headers are missing? (the upgrade handshake fails)
4. What does `proxy_buffering off` help with? (streaming / real-time responses)

📝 **Teacher's Notes**
Newcomers forget `Host $host` and then the app generates wrong absolute URLs. Also note:
`proxy_pass` with a URI (`http://backend/`) vs without changes path handling — a classic
footgun. Show both.

---
⬅️ **Prev:** [5.1 — Location Blocks](./../Phase-05-Location-Blocks/01-location-blocks.md)
➡️ **Next:** [7.1 — Static Files](./../Phase-07-Static-Files/01-static-files.md)
