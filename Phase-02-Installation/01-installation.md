# Module 2.1 — Installation

🎯 **Learning Objective**
Install Nginx on the major platforms (Debian/Ubuntu, Rocky Linux, Docker) and understand the
layout of the resulting configuration tree.

---

📖 **Theory**

**Ubuntu / Debian:**
```bash
sudo apt update
sudo apt install -y nginx
sudo systemctl enable --now nginx
```

**Rocky Linux / RHEL:**
```bash
sudo dnf install -y nginx
sudo systemctl enable --now nginx
```

**Docker** — the lightest, most reproducible path:
```bash
docker run --name nginx -p 8080:80 -d nginx:stable
```

**Kubernetes** — ship Nginx as a Deployment + Service, or use the Ingress Controller:
```bash
helm repo add ingress-nginx https://kubernetes.github.io/ingress-nginx
helm install ingress ingress-nginx/ingress-nginx
```

**Where files live (Debian/Ubuntu):**
```
/etc/nginx/
├── nginx.conf          # main config
├── sites-available/    # enabled/disabled vhosts (Debian style)
├── sites-enabled/      # symlinks → sites-available
├── conf.d/             # drop-in *.conf
└── modules-enabled/    # dynamic modules
/var/log/nginx/         # access.log + error.log
/var/www/html/          # default document root
```

💡 **Analogy**
Installing Nginx is like **renting a storefront**: apt/dnf gives you a pre-built shop on
your machine, Docker drops in a fully-furnished portable kiosk, and Kubernetes is a whole
shopping mall that auto-restocks the kiosk when it breaks.

---

✍️ **Code Example** — a Dockerfile wrapping a custom config:
```dockerfile
FROM nginx:stable
COPY nginx.conf /etc/nginx/nginx.conf
COPY conf.d/ /etc/nginx/conf.d/
EXPOSE 80
# nginx runs in foreground by default inside the image
```

🧪 **Exercise**
1. On your machine, pick one method (Docker recommended) and start Nginx, then curl it.
2. Run the practice file to generate a Dockerfile + install cheat-sheet in a temp dir.

---

✅ **Check Your Understanding**
1. Which package manager does Rocky Linux use? (dnf)
2. What port does `nginx:stable` expose by default? (80)
3. Where do per-site configs live on Debian? (sites-available / sites-enabled)
4. Why prefer Docker for learning? (isolated, reproducible, no system pollution)

📝 **Teacher's Notes**
Warn students: never edit `/etc/nginx/nginx.conf` blindly on a shared host. The Docker route
keeps their laptop clean and matches real CI/CD. Mention `nginx -t` (next phase) before
reload.

---
⬅️ **Prev:** [1.1 — Web Server Fundamentals](./../Phase-01-Web-Server-Fundamentals/01-web-server-fundamentals.md)
➡️ **Next:** [3.1 — Configuration](./../Phase-03-Configuration/01-configuration.md)
