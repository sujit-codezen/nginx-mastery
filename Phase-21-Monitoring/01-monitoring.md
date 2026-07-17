# Module 21.1 — Monitoring

🎯 **Learning Objective**
Expose Nginx's built-in `stub_status` metrics, connect them to a monitoring pipeline, and
understand the key signals (active connections, requests per second, upstream health).

---

📖 **Theory**

Nginx ships a tiny built-in status module (`ngx_http_stub_status_module`) exposing live
counters at a special location. It is off by default and must be compiled in (most packages
include it).

```nginx
location /nginx_status {
    stub_status;
    allow 127.0.0.1;     # restrict to localhost
    deny all;
}
```

Visiting that URL returns plain text: **Active connections**, the **accepts/handled/
requests** totals, and per-state connection counts (reading/writing/waiting). Pair it with:

- **Prometheus + nginx-exporter** — scrapes `stub_status` and exposes gauges.
- **Error-rate tracking** — derive from access logs (count 5xx over time).
- **Performance monitoring** — track `$request_time` p95/p99 from logs.

**What to watch:** connection saturation (`active` near `worker_connections`),
rising 5xx, and a growing `waiting` pool hinting at keepalive/idle issues.

💡 **Analogy**

`stub_status` is the dashboard on a taxi dispatch board: how many cabs are out, how many
requests came in, how many are idle. Without it you're flying blind — you only notice a
problem when customers start complaining.

---

✍️ **Code Example** — protected status endpoint:

```nginx
server {
    listen 80;
    server_name _;

    location /nginx_status {
        stub_status;
        allow 127.0.0.1;
        deny all;
    }

    location / {
        proxy_pass http://127.0.0.1:8000;
    }
}
```

🧪 **Exercise**
1. Add a second `location /healthz` that returns `200 "ok"` for liveness probes.
2. Run the practice file to generate this config and validate it.

---

✅ **Check Your Understanding**
1. What does `stub_status` expose? (active conns, totals, per-state counts)
2. Why restrict `/nginx_status` to localhost? (avoid leaking infra metrics)
3. What Prometheus component scrapes it? (nginx-exporter)
4. Which access-log field reveals slow backends? (`$request_time` / `$upstream_response_time`)

📝 **Teacher's Notes**
Mention that `stub_status` is basic; the commercial NGINX Plus has a far richer live
dashboard. For students, the key lesson is "measure before optimising." Also note
`allow`/`deny` order matters — first match wins.

---

⬅️ **Prev:** [20.1 — Logging](./../Phase-20-Logging/01-logging.md)
➡️ **Next:** [22.1 — Docker Integration](./../Phase-22-Docker-Integration/01-docker-integration.md)
