# 🌐 Nginx Mastery Roadmap (2026)

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Phases](https://img.shields.io/badge/phases-30-269539.svg)](#the-roadmap)
[![Built with](https://img.shields.io/badge/built%20with-Nginx-269539.svg)](https://nginx.org/)
[![PRs Welcome](https://img.shields.io/badge/PRs-welcome-brightgreen.svg)](#contributing)

> **Written by a student, for students.** Every lesson is structured so you can *learn it*
> and then *teach it to someone else*.

Become capable of deploying, securing, scaling, and maintaining **production web
applications with Nginx** — Django, FastAPI, Flask, Next.js, React, Docker, Kubernetes,
AWS, and multi-tenant SaaS.

> 📌 **Prerequisites:** Comfort with Linux and HTTP helps. Pairs well with
> [Linux](../linux-course/README.md), [Docker](../docker-course/README.md),
> [Kubernetes](../kubernetes-course/README.md), [Django](../django-course/README.md),
> [FastAPI](../fastapi-course/README.md), [Next.js](../nextjs-course/README.md),
> [AWS](../aws-course/README.md).

## 🧭 How to use this repo (two hats)

- **🎓 Student hat** — read 📖 Theory, run the `practice/*.sh` (it generates real nginx
  config into a temp dir and validates with `nginx -t` when available), answer ✅
  Check-your-understanding.
- **👨‍🏫 Teacher hat** — use 📝 Teacher's Notes to explain the topic simply and add examples.

Every lesson follows the same layout (see [STYLE.md](./STYLE.md)):

```
🎯 Learning Objective
📖 Theory
💡 Analogy
✍️ Code Example
🧪 Exercise
✅ Check Your Understanding
📝 Teacher's Notes
```

Each module ships a `practice/NN-*.sh` file — every line commented, split into a worked
Part 1 and a **YOUR TURN** Part 2. It writes nginx config to a temp dir and validates it
with `nginx -t` when nginx is installed; otherwise prints it with a friendly note. Always
exits 0.

## ⚙️ Setup

```bash
# Install nginx (local or in a container):
sudo apt install nginx            # Ubuntu/Debian
# or run it:
docker run -p 8080:80 nginx:stable
nginx -v
sudo nginx -t                     # test config
```

## 🗺️ The Roadmap

| # | Phase | Status |
|---|-------|--------|
| 1 | [Web Server Fundamentals](./Phase-01-Web-Server-Fundamentals/) | ✅ done |
| 2 | [Installation](./Phase-02-Installation/) | ✅ done |
| 3 | [Nginx Configuration](./Phase-03-Configuration/) | ✅ done |
| 4 | [Server Blocks](./Phase-04-Server-Blocks/) | ✅ done |
| 5 | [Location Blocks](./Phase-05-Location-Blocks/) | ✅ done |
| 6 | [Reverse Proxy](./Phase-06-Reverse-Proxy/) | ✅ done |
| 7 | [Static Files](./Phase-07-Static-Files/) | ✅ done |
| 8 | [Media Files](./Phase-08-Media-Files/) | ✅ done |
| 9 | [SSL/TLS](./Phase-09-SSL-TLS/) | ✅ done |
| 10 | [Redirects](./Phase-10-Redirects/) | ✅ done |
| 11 | [Compression](./Phase-11-Compression/) | ✅ done |
| 12 | [Caching](./Phase-12-Caching/) | ✅ done |
| 13 | [Load Balancing](./Phase-13-Load-Balancing/) | ✅ done |
| 14 | [Upstreams](./Phase-14-Upstreams/) | ✅ done |
| 15 | [Rate Limiting](./Phase-15-Rate-Limiting/) | ✅ done |
| 16 | [Security](./Phase-16-Security/) | ✅ done |
| 17 | [Authentication](./Phase-17-Authentication/) | ✅ done |
| 18 | [WebSockets](./Phase-18-WebSockets/) | ✅ done |
| 19 | [HTTP/2 & HTTP/3](./Phase-19-HTTP2-HTTP3/) | ✅ done |
| 20 | [Logging](./Phase-20-Logging/) | ✅ done |
| 21 | [Monitoring](./Phase-21-Monitoring/) | ✅ done |
| 22 | [Docker Integration](./Phase-22-Docker-Integration/) | ✅ done |
| 23 | [Kubernetes Integration](./Phase-23-Kubernetes-Integration/) | ✅ done |
| 24 | [Django Deployment](./Phase-24-Django-Deployment/) | ✅ done |
| 25 | [FastAPI Deployment](./Phase-25-FastAPI-Deployment/) | ✅ done |
| 26 | [Flask Deployment](./Phase-26-Flask-Deployment/) | ✅ done |
| 27 | [Next.js Deployment](./Phase-27-Nextjs-Deployment/) | ✅ done |
| 28 | [Enterprise Architecture](./Phase-28-Enterprise-Architecture/) | ✅ done |
| 29 | [Performance Optimization](./Phase-29-Performance-Optimization/) | ✅ done |
| 30 | [Troubleshooting](./Phase-30-Troubleshooting/) | ✅ done |

<details>
<summary><b>Phase 1 — Web Server Fundamentals</b> ✅</summary>

- [M1: What is Nginx, history, event-driven architecture, master/worker processes; reverse vs forward proxy, web server, API gateway, load balancer, HTTP/TCP-UDP proxy, Nginx architecture (event loop, worker_connections, config loading, modules)](./Phase-01-Web-Server-Fundamentals/01-web-server-fundamentals.md)

</details>

<details>
<summary><b>Phase 2 — Installation</b> ✅</summary>

- [M1: Install on Ubuntu/Debian/Rocky Linux/Docker/Kubernetes](./Phase-02-Installation/01-installation.md)

</details>

<details>
<summary><b>Phase 3 — Nginx Configuration</b> ✅</summary>

- [M1: nginx.conf, events{}/http{}/server{}/location{}/upstream{}/map{}/geo{}/stream{}](./Phase-03-Configuration/01-configuration.md)

</details>

<details>
<summary><b>Phase 4 — Server Blocks</b> ✅</summary>

- [M1: Virtual hosts, multiple domains, wildcard domains, subdomains, default server](./Phase-04-Server-Blocks/01-server-blocks.md)

</details>

<details>
<summary><b>Phase 5 — Location Blocks</b> ✅</summary>

- [M1: Location matching — `/`, `=`, `~`, `~*`, `^~`, prefix, regex; priority & matching behavior](./Phase-05-Location-Blocks/01-location-blocks.md)

</details>

<details>
<summary><b>Phase 6 — Reverse Proxy</b> ✅</summary>

- [M1: Proxy Django/FastAPI/Flask/Next.js/React SPA/Node/WebSocket; proxy_pass, proxy_set_header, proxy_redirect, proxy_buffering, proxy_read_timeout, proxy_connect_timeout](./Phase-06-Reverse-Proxy/01-reverse-proxy.md)

</details>

<details>
<summary><b>Phase 7 — Static Files</b> ✅</summary>

- [M1: Serve CSS/JS/images/videos/fonts/PDFs; root, alias, try_files, expires, Cache-Control, Gzip/Brotli](./Phase-07-Static-Files/01-static-files.md)

</details>

<details>
<summary><b>Phase 8 — Media Files</b> ✅</summary>

- [M1: Serve uploads (images/documents/videos); protect private files via app logic](./Phase-08-Media-Files/01-media-files.md)

</details>

<details>
<summary><b>Phase 9 — SSL/TLS</b> ✅</summary>

- [M1: HTTPS, SSL certs, Let's Encrypt, Certbot, TLS versions, cipher suites, HSTS, OCSP stapling, auto renewal](./Phase-09-SSL-TLS/01-ssl-tls.md)

</details>

<details>
<summary><b>Phase 10 — Redirects</b> ✅</summary>

- [M1: HTTP→HTTPS, www↔non-www, domain redirects; 301/302/307/308](./Phase-10-Redirects/01-redirects.md)

</details>

<details>
<summary><b>Phase 11 — Compression</b> ✅</summary>

- [M1: Gzip, Brotli, compression levels, MIME types, performance considerations](./Phase-11-Compression/01-compression.md)

</details>

<details>
<summary><b>Phase 12 — Caching</b> ✅</summary>

- [M1: Browser cache, proxy cache, FastCGI cache (concepts), micro cache, cache headers, Cache-Control, ETag, Last-Modified](./Phase-12-Caching/01-caching.md)

</details>

<details>
<summary><b>Phase 13 — Load Balancing</b> ✅</summary>

- [M1: Round robin, least connections, IP hash, hash, weighted; health checks (concepts), sticky sessions (overview)](./Phase-13-Load-Balancing/01-load-balancing.md)

</details>

<details>
<summary><b>Phase 14 — Upstreams</b> ✅</summary>

- [M1: Multiple Django/FastAPI/Node upstreams; keepalive, fail_timeout, max_fails, backup servers](./Phase-14-Upstreams/01-upstreams.md)

</details>

<details>
<summary><b>Phase 15 — Rate Limiting</b> ✅</summary>

- [M1: Protect login/API/auth/upload; limit_req, limit_conn](./Phase-15-Rate-Limiting/01-rate-limiting.md)

</details>

<details>
<summary><b>Phase 16 — Security</b> ✅</summary>

- [M1: Security headers (CSP/X-Frame-Options/X-Content-Type-Options/Referrer-Policy/Permissions-Policy), hide version, request size limits, basic auth, IP allow/deny, hotlink protection](./Phase-16-Security/01-security.md)

</details>

<details>
<summary><b>Phase 17 — Authentication</b> ✅</summary>

- [M1: Basic auth, JWT proxying, OAuth proxy concepts, header forwarding](./Phase-17-Authentication/01-authentication.md)

</details>

<details>
<summary><b>Phase 18 — WebSockets</b> ✅</summary>

- [M1: Proxy Django Channels/FastAPI WebSockets/Socket.IO; live chat, notifications](./Phase-18-WebSockets/01-websockets.md)

</details>

<details>
<summary><b>Phase 19 — HTTP/2 & HTTP/3</b> ✅</summary>

- [M1: HTTP/2, HTTP/3 (QUIC overview), performance benefits, config basics](./Phase-19-HTTP2-HTTP3/01-http2-http3.md)

</details>

<details>
<summary><b>Phase 20 — Logging</b> ✅</summary>

- [M1: Access/error logs, custom log formats, JSON logs (overview), log rotation](./Phase-20-Logging/01-logging.md)

</details>

<details>
<summary><b>Phase 21 — Monitoring</b> ✅</summary>

- [M1: Stub status, metrics concepts, error tracking, performance monitoring](./Phase-21-Monitoring/01-monitoring.md)

</details>

<details>
<summary><b>Phase 22 — Docker Integration</b> ✅</summary>

- [M1: Nginx in Docker, reverse-proxy containers, compose integration, network config](./Phase-22-Docker-Integration/01-docker-integration.md)

</details>

<details>
<summary><b>Phase 23 — Kubernetes Integration</b> ✅</summary>

- [M1: Ingress controller concepts, Nginx ingress, routing, TLS, annotations](./Phase-23-Kubernetes-Integration/01-kubernetes-integration.md)

</details>

<details>
<summary><b>Phase 24 — Django Deployment</b> ✅</summary>

- [M1: Gunicorn/Uvicorn(ASGI), static/media, SSL, caching, security headers](./Phase-24-Django-Deployment/01-django-deployment.md)

</details>

<details>
<summary><b>Phase 25 — FastAPI Deployment</b> ✅</summary>

- [M1: Uvicorn, Gunicorn+Uvicorn workers, timeouts, compression, caching](./Phase-25-FastAPI-Deployment/01-fastapi-deployment.md)

</details>

<details>
<summary><b>Phase 26 — Flask Deployment</b> ✅</summary>

- [M1: Gunicorn, static files, reverse proxy, security](./Phase-26-Flask-Deployment/01-flask-deployment.md)

</details>

<details>
<summary><b>Phase 27 — Next.js Deployment</b> ✅</summary>

- [M1: Node.js server, static assets, SSR, image optimization, reverse proxy](./Phase-27-Nextjs-Deployment/01-nextjs-deployment.md)

</details>

<details>
<summary><b>Phase 28 — Enterprise Architecture</b> ✅</summary>

- [M1: Design Nginx for CRM/ERP/AI Platform/Sports/Hotel Booking/E-commerce/Multi-Tenant SaaS/Banking — load balancer, SSL, reverse proxy, static assets, API routing, health endpoints](./Phase-28-Enterprise-Architecture/01-enterprise-architecture.md)

</details>

<details>
<summary><b>Phase 29 — Performance Optimization</b> ✅</summary>

- [M1: Worker processes, worker_connections, buffers, keepalive, open file cache, sendfile, TCP optimizations, timeouts](./Phase-29-Performance-Optimization/01-performance-optimization.md)

</details>

<details>
<summary><b>Phase 30 — Troubleshooting</b> ✅</summary>

- [M1: Diagnose 400/403/404/413/429/500/502/503/504; SSL cert issues, permissions, static misconfig, upstream failures, port conflicts, DNS problems](./Phase-30-Troubleshooting/01-troubleshooting.md)

</details>

## 🔗 Related Courses

- [Linux Mastery](../linux-course/README.md) · [Docker Mastery](../docker-course/README.md) · [Kubernetes Mastery](../kubernetes-course/README.md) · [AWS Mastery](../aws-course/README.md)
- [Django Mastery](../django-course/README.md) · [FastAPI Mastery](../fastapi-course/README.md) · [Flask via FastAPI](../fastapi-course/README.md)
- [Next.js Mastery](../nextjs-course/README.md) · [React Mastery](../react-course/README.md)

## 🤝 Contributing

Edit a lesson, improve an analogy, add an exercise, and open a PR. See
[STYLE.md](./STYLE.md) and [CONTRIBUTING.md](./CONTRIBUTING.md).

## 📄 License

MIT — learn freely, teach freely.
