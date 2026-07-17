# Module 20.1 — Logging

🎯 **Learning Objective**
Configure Nginx access and error logs, build a custom `log_format`, and understand JSON
logging and log rotation for production observability.

---

📖 **Theory**

Nginx writes two main logs: **access log** (every request) and **error log** (problems,
at a chosen severity level). Both are set inside `http`, `server`, or `location`.

```nginx
access_log /var/log/nginx/access.log;
error_log  /var/log/nginx/error.log warn;
```

**Custom log format** lets you capture exactly what you need — request time, upstream
address, X-Forwarded-For, and more:

```nginx
log_format main '$remote_addr - $remote_user [$time_local] '
                '"$request" $status $body_bytes_sent '
                'rt=$request_time ua="$http_user_agent"';
access_log /var/log/nginx/access.log main;
```

**JSON logging** (overview) wraps fields in JSON so log shippers (Fluentd, Vector) parse
them without regex. Use `escape=json` to be safe:

```nginx
log_format json escape=json '{'
    '"time":"$time_local","remote_addr":"$remote_addr",'
    '"request":"$request","status":$status}';
```

**Log rotation** is handled by `logrotate` (ships with nginx packages). It renames the file
and signals nginx with `kill -USR1` (or `nginx -s reopen`) so a fresh file is created
without restarting.

💡 **Analogy**

The access log is the hotel's guest register — who came, when, what they did. The error log
is the maintenance call log — only opened when something breaks. Rotation is the night
manager swapping the full book for a fresh one at midnight.

---

✍️ **Code Example** — custom format + both logs:

```nginx
log_format main '$remote_addr - $time_local "$request" '
                'status=$status rt=$request_time '
                'upstream=$upstream_addr ua="$http_user_agent"';

server {
    listen 80;
    server_name example.com;

    access_log /var/log/nginx/example.access.log main;
    error_log  /var/log/nginx/example.error.log warn;

    location / {
        proxy_pass http://127.0.0.1:8000;
    }
}
```

🧪 **Exercise**
1. Add a `log_format json escape=json` block and point `access_log` at it.
2. Run the practice file to generate this logging config and validate it.

---

✅ **Check Your Understanding**
1. What is the difference between access and error logs? (requests vs problems)
2. Why use a custom `log_format`? (capture the exact fields you need)
3. What does `escape=json` protect against? (log injection / invalid JSON)
4. How does `logrotate` avoid restarting nginx? (USR1 signal / reopen)

📝 **Teacher's Notes**
Stress that logging `$request_time` (total) vs `$upstream_response_time` (backend only)
helps pinpoint slowness. Also: high-traffic sites should consider buffering (`buffer=`)
to avoid disk I/O on every request.

---

⬅️ **Prev:** [19.1 — HTTP/2 & HTTP/3](./../Phase-19-HTTP2-HTTP3/01-http2-http3.md)
➡️ **Next:** [21.1 — Monitoring](./../Phase-21-Monitoring/01-monitoring.md)
