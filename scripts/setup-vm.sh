#!/usr/bin/env bash
# VM Erst-Setup: Repo, NGINX, SSL für ernsthorn.kevko.studio
set -euo pipefail

DOMAIN="ernsthorn.kevko.studio"
SITE_DIR="/var/www/${DOMAIN}"
REPO="https://github.com/stukevko/ErnstHorn.git"
NGINX_AVAILABLE="/etc/nginx/sites-available/${DOMAIN}"
NGINX_ENABLED="/etc/nginx/sites-enabled/${DOMAIN}"

echo "╔══════════════════════════════════════════╗"
echo "║  Ernst Horn — VM Setup                   ║"
echo "║  ${DOMAIN}                    ║"
echo "╚══════════════════════════════════════════╝"
echo ""

# Verzeichnis
if [[ ! -d "$SITE_DIR/.git" ]]; then
  echo "▸ Verzeichnis anlegen & klonen …"
  sudo mkdir -p "$SITE_DIR"
  sudo chown -R "$USER:$USER" "$SITE_DIR"
  git clone "$REPO" "$SITE_DIR"
else
  echo "▸ Repo existiert bereits — pull …"
  cd "$SITE_DIR" && git pull origin main
fi

cd "$SITE_DIR"
chmod +x scripts/*.sh 2>/dev/null || true

# NGINX
if [[ ! -f "$NGINX_AVAILABLE" ]]; then
  echo "▸ NGINX Server-Block erstellen …"
  sudo tee "$NGINX_AVAILABLE" > /dev/null <<EOF
server {
    listen 80;
    listen [::]:80;
    server_name ${DOMAIN};

    root ${SITE_DIR};
    index index.html;

    location / {
        try_files \$uri \$uri/ =404;
    }

    add_header X-Frame-Options "SAMEORIGIN" always;
    add_header X-Content-Type-Options "nosniff" always;
    add_header Referrer-Policy "strict-origin-when-cross-origin" always;

    access_log /var/log/nginx/ernsthorn.access.log;
    error_log  /var/log/nginx/ernsthorn.error.log;
}
EOF
  sudo ln -sf "$NGINX_AVAILABLE" "$NGINX_ENABLED"
else
  echo "▸ NGINX Config existiert bereits."
fi

echo "▸ NGINX testen & reload …"
sudo nginx -t
sudo systemctl reload nginx

# SSL
if [[ ! -d "/etc/letsencrypt/live/${DOMAIN}" ]]; then
  echo ""
  echo "▸ SSL-Zertifikat holen (Certbot) …"
  if command -v certbot &>/dev/null; then
    sudo certbot --nginx -d "$DOMAIN"
  else
    echo "⚠ Certbot nicht installiert. Bitte manuell:"
    echo "  sudo apt install -y certbot python3-certbot-nginx"
    echo "  sudo certbot --nginx -d ${DOMAIN}"
  fi
else
  echo "▸ SSL-Zertifikat existiert bereits."
fi

echo ""
echo "✓ Fertig → https://${DOMAIN}"
echo "  Updates: cd ${SITE_DIR} && ./scripts/deploy.sh"
