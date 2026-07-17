# Module 18.1 — WebSockets

🎯 **Learning Objective**
Proxy real-time WebSocket traffic (Django Channels, FastAPI WebSockets, Socket.IO) through
Nginx for live chat and push notifications without breaking the upgrade handshake.

---

📖 **Theory**

WebSockets start as a normal HTTP request and then "upgrade" the connection to a persistent
bidirectional channel. Nginx must pass the `Upgrade` and `Connection` headers through, and it
must use HTTP/1.1 (not the default 1.0) for the upstream connection.

The standard trick uses a `map` to set `Connection` correctly:

```nginx
map $http_upgrade $connection_upgrade {
    default upgrade;
    ''      close;
}
```

This says: if the client sent an `Upgrade` header, keep the connection in "upgrade" mode;
otherwise close it normally. Socket.IO also uses long-polling before upgrading, so the same
location works for both.

**Key directives:**
- `proxy_http_version 1.1;` — required so the upstream keeps the connection alive.
- `proxy_set_header Upgrade $http_upgrade;` — forward the upgrade request.
- `proxy_set_header Connection $connection_upgrade;` — use the mapped value.
- `proxy_read_timeout 3600s;` — WebSockets idle a long time; raise the timeout.

💡 **Analogy**

A WebSocket is like a phone call, while normal HTTP is like mailing a letter. The `Upgrade`
header is the moment the guest says "let's just talk on the phone instead" — Nginx has to
hand over the receiver, not hang up and re-dial every sentence.

---

✍️ **Code Example** — proxy Django Channels / FastAPI / Socket.IO:

```nginx
map $http_upgrade $connection_upgrade {
    default upgrade;
    ''      close;
}

upstream chat_backend {
    server 127.0.0.1:8000;
}

server {
    listen 80;
    server_name chat.example.com;

    location /ws/ {
        proxy_pass http://chat_backend;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection $connection_upgrade;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_read_timeout 3600s;
        proxy_buffering off;
    }

    # Socket.IO also serves long-polling here before upgrading.
    location /socket.io/ {
        proxy_pass http://chat_backend;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection $connection_upgrade;
        proxy_set_header Host $host;
        proxy_read_timeout 3600s;
    }
}
```

🧪 **Exercise**
1. Add a `location /notifications/` that proxies a second upstream on a different port.
2. Run the practice file to generate this WebSocket proxy config and validate it.

---

✅ **Check Your Understanding**
1. Why is `proxy_http_version 1.1` required for WebSockets? (keep-alive / upgrade)
2. What does the `map` block do for the `Connection` header?
3. Why raise `proxy_read_timeout` for `/ws/`? (long idle connections)
4. What happens if `Upgrade` is not forwarded? (handshake fails, falls back to HTTP)

📝 **Teacher's Notes**
The single biggest beginner mistake is setting `Connection "upgrade"` unconditionally — that
breaks every normal HTTP request. The `map` solves it elegantly. Also mention that secure
production setups should terminate TLS and use `wss://`.

---

⬅️ **Prev:** [17.1 — Authentication](./../Phase-17-Authentication/01-authentication.md)
➡️ **Next:** [19.1 — HTTP/2 & HTTP/3](./../Phase-19-HTTP2-HTTP3/01-http2-http3.md)
