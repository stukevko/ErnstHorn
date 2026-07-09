#!/usr/bin/env bash
# VM: Neueste Version vom Repo holen
set -euo pipefail

SITE_DIR="/var/www/ernsthorn.kevko.studio"
DOMAIN="ernsthorn.kevko.studio"

cd "$SITE_DIR"

echo "▸ Pull von GitHub …"
git fetch origin main
git pull origin main

echo "▸ NGINX Config testen …"
sudo nginx -t

echo ""
echo "✓ Live → https://${DOMAIN}"
echo "  $(git log -1 --format='%h %s')"
