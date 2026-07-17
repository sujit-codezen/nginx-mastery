# Module 19.1 — HTTP/2 & HTTP/3

🎯 **Learning Objective**
Enable HTTP/2 and understand HTTP/3 (QUIC) on Nginx to speed up page loads with multiplexing,
header compression, and UDP-based transport.

---

📖 **Theory**

**HTTP/2** runs over a single TCP connection and multiplexes many streams, so browsers no
longer block on "one request at a time." It also compresses headers (HPACK). Enable it with
`http2 on;` on a TLS `listen` — HTTP/2 requires HTTPS in browsers.

```nginx
listen 443 ssl;
http2 on;
```

**HTTP/3** uses QUIC, which runs over UDP instead of TCP and builds encryption in from the
start. It removes the TCP + TLS handshake round-trips, so connections are near-instant. Nginx
supports it experimentally with the `quic` parameter:

```nginx
listen 443 quic reuseport;
http3 on;
```

You also advertise HTTP/3 via the `Alt-Svc` header so clients know to try it:

```nginx
add_header Alt-Svc 'h3=":443"; ma=86400';
```

**Performance wins:** fewer connections, prioritisation of critical assets, 0-RTT resumption.

💡 **Analogy**

HTTP/1.1 is a single-lane toll booth where cars queue one by one. HTTP/2 opens a multi-lane
bridge so many cars cross at once. HTTP/3 builds a teleporter (QUIC/UDP) that skips the booth
entirely after the first visit.

---

✍️ **Code Example** — HTTP/2 plus HTTP/3 (QUIC) config:

```nginx
server {
    # HTTP/2 over TLS
    listen 443 ssl;
    http2 on;

    # HTTP/3 (QUIC) over UDP — requires a QUIC-capable nginx build
    listen 443 quic reuseport;
    http3 on;

    server_name example.com;

    ssl_certificate     /etc/nginx/ssl/example.com.crt;
    ssl_certificate_key /etc/nginx/ssl/example.com.key;

    # Tell browsers HTTP/3 is available
    add_header Alt-Svc 'h3=":443"; ma=86400';

    location / {
        root /var/www/html;
        index index.html;
    }
}
```

🧪 **Exercise**
1. Add a redirect from port 80 to 443 so all traffic upgrades to HTTP/2/3.
2. Run the practice file to generate this config and validate it if Nginx is present.

---

✅ **Check Your Understanding**
1. Why does browser HTTP/2 require TLS? (mandated by spec / browser policy)
2. What transport does HTTP/3 use and why is it faster? (UDP/QUIC, fewer handshakes)
3. What does the `Alt-Svc` header do? (advertises HTTP/3 support)
4. What does `reuseport` help with on the `quic` listener? (parallel socket binding)

📝 **Teacher's Notes**
Warn students that stock OS nginx packages often lack HTTP/3; they may need the official
nginx-plus or a built-from-source binary. Emphasise HTTP/2 is the safe default today, HTTP/3
is the forward-looking bonus.

---

⬅️ **Prev:** [18.1 — WebSockets](./../Phase-18-WebSockets/01-websockets.md)
➡️ **Next:** [20.1 — Logging](./../Phase-20-Logging/01-logging.md)
