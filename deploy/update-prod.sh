#!/usr/bin/env bash
set -euo pipefail

cd /var/www/shieldxssl
tar -xzf /tmp/shieldxssl-deploy.tar.gz

JWT_SECRET_VALUE="$(grep '^JWT_SECRET=' .env | cut -d= -f2- || true)"
if [ -z "$JWT_SECRET_VALUE" ]; then
  JWT_SECRET_VALUE="$(openssl rand -hex 32)"
fi

cat > .env <<EOF
DATABASE_URL=file:./dev.db
JWT_SECRET=$JWT_SECRET_VALUE
APP_URL=https://shieldxssl.com
NEXT_PUBLIC_SITE_URL=https://shieldxssl.com
PAYPAL_PAYMENT_EMAIL=billing@shieldxssl.com
SMTP_HOST=
SMTP_PORT=587
SMTP_USER=
SMTP_PASS=
SMTP_FROM=ShieldxSSL <no-reply@shieldxssl.com>
EOF

chmod 600 .env
npm ci
npm run build
pm2 restart shieldxssl --update-env
pm2 save
