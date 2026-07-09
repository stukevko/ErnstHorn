# Deployment: ernsthorn.kevko.studio

Dritte Site auf der bestehenden VM — neben `kevko.studio` und `stuebau.kevko.studio`.

---

## Quick Reference

```bash
# ── LOKAL (Mac) ──────────────────────────────────────────
./scripts/ship.sh                          # Alles committen & pushen

# ── VM — ERSTMALIG (einmalig) ─────────────────────────────
curl -fsSL https://raw.githubusercontent.com/stukevko/ErnstHorn/main/scripts/setup-vm.sh | bash

# ── VM — UPDATE (nach jedem Push) ─────────────────────────
cd /var/www/ernsthorn.kevko.studio && ./scripts/deploy.sh
```

---

## 1. DNS

| Typ | Name | Wert |
|-----|------|------|
| A | `ernsthorn` | `<VM-IP>` |

Prüfen:

```bash
dig +short ernsthorn.kevko.studio
```

---

## 2. Erst-Setup auf der VM (einmalig)

Per SSH auf die VM:

```bash
ssh user@deine-vm-ip
```

Dann **ein Befehl**:

```bash
curl -fsSL https://raw.githubusercontent.com/stukevko/ErnstHorn/main/scripts/setup-vm.sh | bash
```

Das Skript macht automatisch:
- Verzeichnis `/var/www/ernsthorn.kevko.studio`
- `git clone` vom Repo
- NGINX Server-Block
- Site aktivieren & NGINX reload
- Certbot SSL für `ernsthorn.kevko.studio`

> Certbot muss interaktiv bestätigt werden (E-Mail, AGB). Falls Certbot schon auf der VM läuft, reicht am Ende manuell:
> `sudo certbot --nginx -d ernsthorn.kevko.studio`

---

## 3. Manuelles Setup (Alternative)

### Repo klonen

```bash
sudo mkdir -p /var/www/ernsthorn.kevko.studio
sudo chown -R $USER:$USER /var/www/ernsthorn.kevko.studio
git clone https://github.com/stukevko/ErnstHorn.git /var/www/ernsthorn.kevko.studio
```

### NGINX Config

```bash
sudo nano /etc/nginx/sites-available/ernsthorn.kevko.studio
```

```nginx
server {
    listen 80;
    listen [::]:80;
    server_name ernsthorn.kevko.studio;

    root /var/www/ernsthorn.kevko.studio;
    index index.html;

    location / {
        try_files $uri $uri/ =404;
    }

    add_header X-Frame-Options "SAMEORIGIN" always;
    add_header X-Content-Type-Options "nosniff" always;
    add_header Referrer-Policy "strict-origin-when-cross-origin" always;

    access_log /var/log/nginx/ernsthorn.access.log;
    error_log  /var/log/nginx/ernsthorn.error.log;
}
```

Aktivieren:

```bash
sudo ln -sf /etc/nginx/sites-available/ernsthorn.kevko.studio /etc/nginx/sites-enabled/
sudo nginx -t && sudo systemctl reload nginx
```

### SSL

```bash
sudo certbot --nginx -d ernsthorn.kevko.studio
```

---

## 4. Updates deployen

Nach Änderungen lokal pushen:

```bash
./scripts/ship.sh
```

Auf der VM:

```bash
cd /var/www/ernsthorn.kevko.studio && ./scripts/deploy.sh
```

Oder als One-Liner von lokal per SSH:

```bash
ssh user@deine-vm-ip 'cd /var/www/ernsthorn.kevko.studio && git pull origin main'
```

---

## 5. Alle Sites auf der VM

| Domain | Pfad |
|--------|------|
| `kevko.studio` | `/var/www/kevko.studio` (o.ä.) |
| `stuebau.kevko.studio` | `/var/www/stuebau.kevko.studio` |
| `ernsthorn.kevko.studio` | `/var/www/ernsthorn.kevko.studio` |

Jede Domain = eigener NGINX-Block + eigenes Let's-Encrypt-Zertifikat.

---

## Troubleshooting

```bash
# NGINX Config testen
sudo nginx -t

# Logs live
sudo tail -f /var/log/nginx/ernsthorn.error.log

# SSL erneuern (Test)
sudo certbot renew --dry-run

# Welche Sites sind aktiv?
ls -la /etc/nginx/sites-enabled/
```

| Problem | Lösung |
|---------|--------|
| Falsche Seite | `server_name` in Config prüfen |
| 404 | `root`-Pfad und `index.html` vorhanden? |
| SSL-Fehler | DNS propagiert? `dig ernsthorn.kevko.studio` |
| Certbot Fehler | Port 80 erreichbar? `curl -I http://ernsthorn.kevko.studio` |
