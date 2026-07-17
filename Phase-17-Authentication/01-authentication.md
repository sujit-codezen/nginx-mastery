# Module 17.1 — Authentication

🎯 **Learning Objective**
Gate content with HTTP Basic Auth, proxy JWT-validated requests, understand OAuth proxy
patterns, and forward auth headers to your backend.

---

📖 **Theory**

**Basic Auth** (`auth_basic`): nginx prompts for a username/password, checked against an
`htpasswd`-generated file. Simple, but credentials are sent (base64) on every request — always
pair with HTTPS.

**JWT proxying**: nginx cannot validate JWTs without a module (e.g. `ngx_http_auth_jwt_module`
in nginx-plus, or Lua/OpenResty). The common pattern: terminate TLS, then proxy to an auth
service or let the backend validate the `Authorization: Bearer` header.

**OAuth proxy concepts**: run a sidecar (e.g. OAuth2 Proxy) that authenticates via Google/GitHub,
sets a session cookie, and injects headers like `X-User` before proxying to nginx/backend.

**Header forwarding**: pass identity to the app with `proxy_set_header X-User $remote_user;`
(works with basic auth) or `proxy_set_header Authorization $http_authorization;`.

---

💡 **Analogy**
Authentication is the ID check at a secure entrance: Basic Auth is a clipboard with a name
list; an OAuth proxy is a professional badge-scanner; the header you forward is the staff
lanyard the inner office trusts.

---

✍️ **Code Example**

```nginx
# Generate credentials once: htpasswd -c /etc/nginx/.htpasswd alice
server {
    listen 443 ssl;
    server_name example.com;

    ssl_certificate     /etc/letsencrypt/live/example.com/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/example.com/privkey.pem;

    location /private {
        auth_basic "Restricted";
        auth_basic_user_file /etc/nginx/.htpasswd;

        # Forward the authenticated username to the backend
        proxy_set_header X-User $remote_user;
        proxy_pass http://app_pool;
    }

    # Forward the bearer token through to the API
    location /api {
        proxy_set_header Authorization $http_authorization;
        proxy_pass http://app_pool;
    }
}
```

```bash
# Create a password file
sudo htpasswd -c /etc/nginx/.htpasswd alice
```

---

🧪 **Exercise**
1. Add `auth_basic` to a `/admin` location and forward `X-User` to the backend.
2. Run `01-authentication-practice.sh` to generate and validate the config.

---

✅ **Check Your Understanding**
1. Why must Basic Auth always use HTTPS?
2. What does `$remote_user` contain after `auth_basic` succeeds?
3. Why can't vanilla nginx validate JWTs by default?
4. What role does an OAuth proxy play?
5. Why forward `Authorization` to the backend instead of stripping it?

📝 **Teacher's Notes**
Clarify Basic Auth is not encryption — it's just base64. For real APIs push JWT validation to
the backend or a gateway. Show `curl -u alice:password` to demo. Emphasize header forwarding
is how the app knows *who* logged in.

---
⬅️ **Prev:** [16.1 — Security](./../Phase-16-Security/01-security.md)
➡️ **Next:** [18.1 — WebSockets](./../Phase-18-WebSockets/01-websockets.md)
