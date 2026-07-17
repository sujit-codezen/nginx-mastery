# Module 13.1 — Load Balancing

🎯 **Learning Objective**
Distribute traffic across multiple backend servers using nginx upstream algorithms and
understand health checks and session stickiness.

---

📖 **Theory**

A **load balancer** spreads incoming requests across a pool of servers so no single machine
is overwhelmed and the service survives individual failures. Define the pool in an
`upstream` block and `proxy_pass` to it.

**Algorithms**:
- `round-robin` (default) — requests handed out in turn.
- `least_conn` — send to the server with the fewest active connections.
- `ip_hash` — same client IP always hits the same server (session stickiness via hash).
- `hash $request_uri` — consistent hashing on a key.
- **weighted** — `server x weight=3;` gives a server more share.

**Health checks** (commercial/nginx-plus has active checks; open source relies on
`max_fails`/`fail_timeout` passive marking). **Sticky sessions** keep a user on one backend
— useful for non-shared session state (prefer shared sessions instead).

---

💡 **Analogy**
Load balancing is a busy restaurant's host seating guests at whichever table is free, rather
than making everyone queue for the one popular table.

---

✍️ **Code Example**

```nginx
upstream backend {
    # round-robin (default) with a weighted server
    server 10.0.0.1:8000 weight=3;
    server 10.0.0.2:8000;

    # least connections for these
    least_conn;
}

upstream sessions {
    ip_hash;                 # sticky per client IP
    server 10.0.0.3:8000;
    server 10.0.0.4:8000;
}

server {
    listen 80;
    location / {
        proxy_pass http://backend;
    }
}
```

---

🧪 **Exercise**
1. Create an `upstream` with a weighted round-robin server and a `least_conn` group.
2. Run `01-load-balancing-practice.sh` to generate and validate the config.

---

✅ **Check Your Understanding**
1. What is the default load-balancing algorithm?
2. When would you use `least_conn`?
3. What problem does `ip_hash` solve — and what is its downside?
4. What does `weight=` do?
5. Why are active health checks preferable to passive?

📝 **Teacher's Notes**
Warn that `ip_hash` breaks if clients share NAT IPs. Push students toward shared session
stores (Redis) over stickiness. Note open-source health checks are passive only.

---
⬅️ **Prev:** [12.1 — Caching](./../Phase-12-Caching/01-caching.md)
➡️ **Next:** [14.1 — Upstreams](./../Phase-14-Upstreams/01-upstreams.md)
