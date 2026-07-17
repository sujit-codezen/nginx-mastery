# Module 11.1 — Compression

🎯 **Learning Objective**
Shrink responses to speed up page loads using Gzip and Brotli, and tune compression levels,
MIME types, and minimum lengths.

---

📖 **Theory**

**Compression** reduces the bytes sent over the wire for text-based assets (HTML, CSS, JS,
JSON). The browser advertises support via `Accept-Encoding`; nginx compresses and adds
`Content-Encoding`.

**Gzip** is built into nginx (`ngx_http_gzip_module`). Key directives:
- `gzip on;` — enable it.
- `gzip_types` — which MIME types to compress (text/*, application/json, etc.).
- `gzip_comp_level` — 1–9; higher = smaller but more CPU.
- `gzip_min_length` — skip tiny files (overhead not worth it).

**Brotli** (`ngx_brotli_module`, often a dynamic module) typically compresses better than
Gzip, especially at the same speed. Use `brotli on; brotli_types; brotli_comp_level;`.

**Trade-off**: compression costs CPU. Static assets are often pre-compressed; for dynamic
content, modest levels (4–6) are a good balance.

---

💡 **Analogy**
Compression is vacuum-sealing clothes before shipping: smaller box, cheaper postage. The
receiver (browser) unpacks at the door. Brotli is a better vacuum bag than Gzip.

---

✍️ **Code Example**

```nginx
# Gzip
gzip on;
gzip_comp_level 5;
gzip_min_length 1024;
gzip_types text/plain text/css application/json application/javascript text/xml;
gzip_proxied any;

# Brotli (if module loaded)
brotli on;
brotli_comp_level 6;
brotli_types text/plain text/css application/json application/javascript text/xml;
```

```bash
# Verify a response is compressed
curl -H "Accept-Encoding: gzip" -I http://localhost/
```

---

🧪 **Exercise**
1. Add a `gzip` block compressing JSON and CSS at level 4 with a 1KB minimum.
2. Run `01-compression-practice.sh` to generate and validate a compression config.

---

✅ **Check Your Understanding**
1. Which header tells nginx the browser supports compression?
2. Why set `gzip_min_length`?
3. What is the CPU vs size trade-off of `gzip_comp_level`?
4. When would you prefer Brotli over Gzip?
5. Why might you pre-compress static files instead of compressing on the fly?

📝 **Teacher's Notes**
Students often compress images (already compressed) — clarify `gzip_types` should exclude
binaries. Show the byte difference with `curl --compressed`. Note Brotli needs the module.

---
⬅️ **Prev:** [10.1 — Redirects](./../Phase-10-Redirects/01-redirects.md)
➡️ **Next:** [12.1 — Caching](./../Phase-12-Caching/01-caching.md)
