#!/usr/bin/env bash
# Ship the Ikemen Club landing page to the box behind ikemen.club.
# Usage: ./deploy/deploy.sh
# Static site: nginx serves index.html + Hero_Image.jpeg straight from /var/www/IkemenClub/current.
set -euo pipefail

HOST="${DEPLOY_HOST:-actuallyHostThemAll}"
SITE_DIR=/var/www/IkemenClub/current
VHOST_NAME=ikemen.club

cd "$(dirname "$0")/.."

# 1. Files first, so the vhost never points at an empty directory.
ssh "$HOST" "mkdir -p $SITE_DIR && chmod 755 /var/www/IkemenClub $SITE_DIR"
rsync -az index.html Hero_Image.jpeg "$HOST:$SITE_DIR/"
ssh "$HOST" "chown root:root $SITE_DIR/index.html $SITE_DIR/Hero_Image.jpeg && chmod 644 $SITE_DIR/index.html $SITE_DIR/Hero_Image.jpeg"   # macOS rsync has no --chmod/--chown

# 2. vhost, rolled back if nginx rejects it.
scp -q "deploy/$VHOST_NAME.nginx" "$HOST:/tmp/$VHOST_NAME.nginx"
ssh "$HOST" "set -e
  VHOST=/etc/nginx/sites-available/$VHOST_NAME
  if [ -f \$VHOST ]; then cp -p \$VHOST /tmp/$VHOST_NAME.nginx.prev; else rm -f /tmp/$VHOST_NAME.nginx.prev; fi
  install -m 644 /tmp/$VHOST_NAME.nginx \$VHOST
  ln -sfn \$VHOST /etc/nginx/sites-enabled/$VHOST_NAME
  if nginx -t 2>/dev/null; then
    systemctl reload nginx
  else
    if [ -f /tmp/$VHOST_NAME.nginx.prev ]; then
      cp -p /tmp/$VHOST_NAME.nginx.prev \$VHOST
    else
      rm -f /etc/nginx/sites-enabled/$VHOST_NAME \$VHOST
    fi
    echo 'nginx rejected deploy/$VHOST_NAME.nginx; kept the previous vhost' >&2
    exit 1
  fi"

# 3. Smoke test through nginx on the box.
ssh "$HOST" "curl -fsS --resolve $VHOST_NAME:443:127.0.0.1 -o /tmp/$VHOST_NAME.smoke.html https://$VHOST_NAME/ \
  && grep -q 'IKEMEN CLUB' /tmp/$VHOST_NAME.smoke.html \
  && echo '$VHOST_NAME is up' \
  || { echo '$VHOST_NAME failed its smoke test' >&2; exit 1; }"

echo "Live at https://$VHOST_NAME"
