# Module 1.1 — Web Server Fundamentals

🎯 **Learning Objective**
Understand what Nginx is, how it fits into modern infrastructure, and the event-driven
architecture that lets it handle thousands of connections with tiny resource usage.

---

📖 **Theory**

**Nginx** (pronounced "engine-x") is a high-performance web server, reverse proxy, load
balancer, and HTTP cache created by Igor Sysoev and first released in 2004. It was built
to solve the **C10K problem** — serving 10,000+ concurrent connections efficiently.

**What it can be:**
- **Web server** — serve static files (HTML, CSS, JS, images) directly.
- **Reverse proxy** — sit in front of app servers (Django, FastAPI, Node) and forward
  requests to them, shielding the backend.
- **Load balancer** — distribute traffic across many backend nodes.
- **API gateway** — route, authenticate, and rate-limit API requests.
- **Forward proxy** — fetch resources on behalf of clients (less common usage).
- **HTTP / TCP / UDP proxy** — the `stream{}` context proxies raw TCP/UDP (e.g. MySQL, DNS).

**Architecture — master/worker:**
Nginx spawns a single **master process** (reads config, manages workers) and several
**worker processes** (handle actual connections). Workers are event-driven, not threaded:
each worker uses an **event loop** (epoll/kqueue) to multiplex many connections onto a
single OS thread. This avoids the per-connection thread/process overhead of old servers.

Key directives:
```nginx
events {
    worker_connections 1024;   # max connections per worker
    # use epoll;               # (Linux) event method, auto-selected
}
```
With `worker_processes auto;` and `worker_connections 1024;`, Nginx can handle
`workers × 1024` simultaneous connections.

**Reverse vs forward proxy:**
- *Reverse proxy* faces the internet and proxies to internal servers (Nginx ↔ your app).
- *Forward proxy* faces the client and proxies to the internet (corporate proxy).

💡 **Analogy**
Nginx is a **smart receptionist** in a huge office building. Visitors (requests) arrive at
the front desk; the receptionist (worker + event loop) instantly knows which office
(backend) to send each visitor to, without ever walking them there personally. One
receptionist handles a long line by rapidly routing, not by spawning a new clone per visitor.

---

✍️ **Code Example** — the smallest valid config that boots Nginx:
```nginx
# nginx.conf — minimal skeleton
worker_processes auto;        # let Nginx pick worker count

events {
    worker_connections 1024;  # concurrent connections per worker
}

http {
    server {
        listen 80;
        server_name _;        # catch-all (default) server
        location / {
            return 200 "Hello from Nginx!\n";
        }
    }
}
```

🧪 **Exercise**
1. Draw a diagram of: Browser → Nginx (reverse proxy) → 2 FastAPI backends. Label which
   side is "client" and which is "upstream."
2. Run the practice file to generate and (if installed) validate a minimal config.

---

✅ **Check Your Understanding**
1. What problem was Nginx originally built to solve? (the C10K concurrent-connection problem)
2. What is the difference between the master and worker processes?
3. Name three roles Nginx can play besides a web server.
4. Why is an event loop more efficient than one-thread-per-connection?

📝 **Teacher's Notes**
Beginners conflate "web server" and "application server." Clarify: Nginx serves files and
routes; your Python/Node code *runs* the app. Hook question: "If Nginx can serve files, why
do we even need a backend?" (dynamic content, databases, auth logic.)

---
⬅️ **Prev:** —
➡️ **Next:** [2.1 — Installation](./../Phase-02-Installation/01-installation.md)
