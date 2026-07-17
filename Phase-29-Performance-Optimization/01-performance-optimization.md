# Module 29.1 — Performance Optimization

🎯 **Learning Objective**
Tune the Nginx core for high throughput: worker processes, connections, buffers, file
caching, sendfile, TCP options, and timeouts.

---

📖 **Theory**

Nginx performance starts at the `events` and top-level `http` block. The goal is to let each
worker handle many concurrent connections cheaply.

```nginx
worker_processes auto;          # one worker per CPU core
events {
    worker_connections 10240;   # max connections per worker
}
```

**Serving files fast:**
- `sendfile on;` — zero-copy file transfer from disk to socket.
- `tcp_nopush on;` — batch headers with the first data packet.
- `tcp_nodelay on;` — low latency for small interactive responses.

**Caching opened files** avoids repeated `stat()` syscalls:

```nginx
open_file_cache max=10000 inactive=60s;
open_file_cache_valid 60s;
open_file_cache_min_uses 2;
```

**Keepalive** lets clients reuse connections: `keepalive_timeout 65;`. Pair with sensible
`client_body_timeout` / `client_header_timeout` so slow clients don't hog workers.

💡 **Analogy**

`worker_processes` is hiring one cashier per checkout lane. `worker_connections` is how many
shoppers each cashier can juggle at once. `open_file_cache` is memorising where the milk is
instead of re-reading the store map on every trip. `sendfile` is handing the item straight
over the counter instead of walking it through the back.

---

✍️ **Code Example** — performance-tuned core:

```nginx
worker_processes auto;

events {
    worker_connections 10240;
    use epoll;
    multi_accept on;
}

http {
    sendfile on;
    tcp_nopush on;
    tcp_nodelay on;

    keepalive_timeout 65;
    client_body_timeout 12s;
    client_header_timeout 12s;

    open_file_cache max=10000 inactive=60s;
    open_file_cache_valid 60s;
    open_file_cache_min_uses 2;
    open_file_cache_errors on;

    gzip on;

    server {
        listen 80;
        server_name _;
        location / { return 200 "optimized\n"; }
    }
}
```

🧪 **Exercise**
1. Add `server_tokens off;` to reduce header bloat and info leakage.
2. Run the practice file to generate this tuned config and validate it.

---

✅ **Check Your Understanding**
1. What does `worker_processes auto` do? (spawns one worker per CPU core)
2. Why is `sendfile on` faster? (zero-copy, no user-space bounce)
3. What does `open_file_cache` avoid? (repeated stat/open syscalls)
4. What do the `client_*_timeout` directives protect against? (slow-client resource hogging)

📝 **Teacher's Notes**
`use epoll` is Linux-only; on BSD it's `kqueue` (Nginx auto-selects, so usually omit). The
real lever for most apps is `worker_connections` × `worker_processes` = max concurrent. Also
mention `multi_accept on` to grab all pending connections at once.

---

⬅️ **Prev:** [28.1 — Enterprise Architecture](./../Phase-28-Enterprise-Architecture/01-enterprise-architecture.md)
➡️ **Next:** [30.1 — Troubleshooting](./../Phase-30-Troubleshooting/01-troubleshooting.md)
