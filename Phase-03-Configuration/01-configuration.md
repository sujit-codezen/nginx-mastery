# Module 3.1 — Configuration

🎯 **Learning Objective**
Read and write the Nginx configuration file, recognize its nested **context blocks**, and
know which directives belong where.

---

📖 **Theory**

The main file is `/etc/nginx/nginx.conf`. It is a tree of **contexts** (blocks wrapped in
`{}`). Directives inside a context inherit downward; some directives are only valid in
certain contexts.

**Top-level & major contexts:**
```nginx
# main (no braces) — global: user, worker_processes, pid
worker_processes auto;

events {            # connection processing
    worker_connections 1024;
}

http {             # web/HTTP traffic (the big one)
    server {        # a virtual host (see Phase 4)
        listen 80;
        location / { }   # URI routing (see Phase 5)
    }
    upstream backend {   # named group of backends (see Phase 6)
        server 127.0.0.1:8000;
    }
    map $host $is_api {  # variable mapping
        default 0;
        api.example.com 1;
    }
    geo $ip $allowed {   # IP-based mapping
        default 0;
        10.0.0.0/8 1;
    }
}

stream {           # raw TCP/UDP proxying (not HTTP)
    server {
        listen 3306;
        proxy_pass db:3306;
    }
}
```

**Golden rules:**
- Contexts nest: `http` → `server` → `location`.
- A semicolon ends every simple directive; blocks end with `}`.
- `include` pulls in other files (e.g. `include /etc/nginx/conf.d/*.conf;`).

💡 **Analogy**
The config is a **Russian nesting doll**: the outermost doll (`http`) holds server dolls,
each holding location dolls. A rule written on the big doll applies to all smaller dolls
unless a smaller one overrides it.

---

✍️ **Code Example** — a skeleton exercising every context:
```nginx
user www-data;
worker_processes auto;
error_log /var/log/nginx/error.log;

events { worker_connections 1024; }

http {
    include /etc/nginx/mime.types;
    server {
        listen 80;
        server_name example.com;
        location / { return 200 "ok"; }
    }
    upstream app { server 127.0.0.1:8000; }
    map $uri $flag { default 0; ~^/api 1; }
    geo $remote_addr $internal { default 0; 127.0.0.1 1; }
}

stream {
    server { listen 3306; proxy_pass 127.0.0.1:3306; }
}
```

🧪 **Exercise**
1. List which contexts can contain a `server{}` block. (`http` and `stream`)
2. Run the practice file to write this full skeleton and validate it if Nginx exists.

---

✅ **Check Your Understanding**
1. Which context holds `location{}`? (`server`, inside `http`)
2. What does `include` do? (reads another config file in place)
3. Name two non-HTTP contexts shown above. (`stream`, and block types like `upstream`/`map`/`geo`)
4. Why end simple directives with `;`? (so the parser knows the statement is complete)

📝 **Teacher's Notes**
Students trip on missing semicolons and misplaced braces — that's why `nginx -t` is your
best friend. Drill: "context determines where a directive is legal." Show the error message
for a misplaced directive to make it concrete.

---
⬅️ **Prev:** [2.1 — Installation](./../Phase-02-Installation/01-installation.md)
➡️ **Next:** [4.1 — Server Blocks](./../Phase-04-Server-Blocks/01-server-blocks.md)
