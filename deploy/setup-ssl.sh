#!/usr/bin/env bash
set -euo pipefail

sudo mkdir -p /var/www/certbot

sudo tee /etc/nginx/sites-available/shieldxssl >/dev/null <<'NGINX'
server {
    listen 80;
    listen [::]:80;
    server_name shieldxssl.com www.shieldxssl.com 54.162.97.19 _;

    location /.well-known/acme-challenge/ {
        root /var/www/certbot;
    }

    location / {
        proxy_pass http://127.0.0.1:3000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_set_header Host $host;
        proxy_set_header X-Forwarded-Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_cache_bypass $http_upgrade;
    }
}
NGINX

sudo nginx -t
sudo systemctl reload nginx

sudo certbot certonly \
  --webroot \
  -w /var/www/certbot \
  -d shieldxssl.com \
  -d www.shieldxssl.com \
  --non-interactive \
  --agree-tos \
  --email admin@shieldxssl.com \
  --keep-until-expiring

sudo tee /etc/nginx/sites-available/shieldxssl >/dev/null <<'NGINX'
server {
    listen 80;
    listen [::]:80;
    server_name shieldxssl.com www.shieldxssl.com 54.162.97.19 _;

    location /.well-known/acme-challenge/ {
        root /var/www/certbot;
    }

    location / {
        return 301 https://shieldxssl.com$request_uri;
    }
}

server {
    listen 443 ssl http2;
    listen [::]:443 ssl http2;
    server_name www.shieldxssl.com;

    ssl_certificate /etc/letsencrypt/live/shieldxssl.com/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/shieldxssl.com/privkey.pem;
    include /etc/letsencrypt/options-ssl-nginx.conf;
    ssl_dhparam /etc/letsencrypt/ssl-dhparams.pem;

    return 301 https://shieldxssl.com$request_uri;
}

server {
    listen 443 ssl http2;
    listen [::]:443 ssl http2;
    server_name shieldxssl.com;

    ssl_certificate /etc/letsencrypt/live/shieldxssl.com/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/shieldxssl.com/privkey.pem;
    include /etc/letsencrypt/options-ssl-nginx.conf;
    ssl_dhparam /etc/letsencrypt/ssl-dhparams.pem;

    client_max_body_size 10M;

    location / {
        proxy_pass http://127.0.0.1:3000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_set_header Host $host;
        proxy_set_header X-Forwarded-Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_cache_bypass $http_upgrade;
    }
}
NGINX

sudo nginx -t
sudo systemctl reload nginx
sudo systemctl enable certbot.timer
