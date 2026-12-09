#!/usr/bin/env bash
set -Eeuo pipefail

BUCKET="${1:?S3 bucket is required}"
KEY="${2:?S3 artifact key is required}"

APP_ROOT="/opt/assessment-notes"
RELEASE_ID="$(basename "$KEY" .zip)"
RELEASE_DIR="$APP_ROOT/releases/$RELEASE_ID"
CURRENT="$APP_ROOT/current"
DATA_DIR="/var/lib/assessment-notes"
SERVICE="assessment-notes"
NGINX_DROPIN="/etc/nginx/default.d/assessment-notes.conf"
ZIP_FILE="/tmp/assessment-notes-$RELEASE_ID.zip"

if [[ ! "$RELEASE_ID" =~ ^[a-f0-9]{40}$ ]]; then
    echo "Invalid release ID: $RELEASE_ID"
    exit 1
fi

PREVIOUS_RELEASE=""
if [[ -L "$CURRENT" ]]; then
    PREVIOUS_RELEASE="$(readlink -f "$CURRENT")"
fi

rollback() {
    echo "Deployment failed. Rolling back."

    if [[ -n "$PREVIOUS_RELEASE" && -d "$PREVIOUS_RELEASE" ]]; then
        ln -sfn "$PREVIOUS_RELEASE" "$APP_ROOT/current.rollback"
        mv -Tf "$APP_ROOT/current.rollback" "$CURRENT"
        systemctl restart "$SERVICE" || true
    else
        rm -f "$CURRENT"
        systemctl stop "$SERVICE" || true
        rm -f "$NGINX_DROPIN"
        nginx -t && systemctl reload nginx || true
    fi
}

echo "Preparing deployment: $RELEASE_ID"

dnf install -y python3 python3-pip unzip curl

if ! id assessment-notes >/dev/null 2>&1; then
    useradd --system \
        --home-dir "$APP_ROOT" \
        --shell /sbin/nologin \
        assessment-notes
fi

mkdir -p "$APP_ROOT/releases" "$DATA_DIR"
chown -R assessment-notes:assessment-notes "$DATA_DIR"

aws s3 cp "s3://$BUCKET/$KEY" "$ZIP_FILE"

mkdir -p "$RELEASE_DIR"
unzip -oq "$ZIP_FILE" -d "$RELEASE_DIR"
rm -f "$ZIP_FILE"

test -f "$RELEASE_DIR/run.py"
test -f "$RELEASE_DIR/requirements.txt"
test -f "$RELEASE_DIR/app/__init__.py"

python3 -m venv "$RELEASE_DIR/venv"
"$RELEASE_DIR/venv/bin/pip" install \
    --no-cache-dir \
    -r "$RELEASE_DIR/requirements.txt"

chown -R assessment-notes:assessment-notes "$RELEASE_DIR"

cat > /etc/systemd/system/assessment-notes.service <<'UNIT'
[Unit]
Description=Assessment Flask Notes Application
After=network.target

[Service]
User=assessment-notes
Group=assessment-notes
WorkingDirectory=/opt/assessment-notes/current
Environment="DATABASE_URL=sqlite:////var/lib/assessment-notes/notes.db"
ExecStart=/opt/assessment-notes/current/venv/bin/gunicorn --bind 127.0.0.1:8000 --workers 2 run:app
Restart=always
RestartSec=5

[Install]
WantedBy=multi-user.target
UNIT

ln -sfn "$RELEASE_DIR" "$APP_ROOT/current.new"
mv -Tf "$APP_ROOT/current.new" "$CURRENT"

systemctl daemon-reload
systemctl enable "$SERVICE"

if ! systemctl restart "$SERVICE"; then
    rollback
    exit 1
fi

HEALTHY=0
for attempt in $(seq 1 30); do
    if curl -fsS http://127.0.0.1:8000/health; then
        HEALTHY=1
        break
    fi
    sleep 2
done

if [[ "$HEALTHY" -ne 1 ]]; then
    echo "Application health check failed."
    journalctl -u "$SERVICE" -n 50 --no-pager || true
    rollback
    exit 1
fi

# Preserve the original Task 3 landing page before proxying traffic.
mkdir -p /var/backups

if [[ ! -f /var/backups/task3-nginx-index.html ]] &&
   [[ -f /usr/share/nginx/html/index.html ]]; then
    cp /usr/share/nginx/html/index.html /var/backups/task3-nginx-index.html
fi

cat > "$NGINX_DROPIN" <<'NGINX'
location / {
    proxy_pass http://127.0.0.1:8000;
    proxy_set_header Host $host;
    proxy_set_header X-Real-IP $remote_addr;
    proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    proxy_set_header X-Forwarded-Proto $scheme;
}
NGINX

if ! nginx -t; then
    rollback
    exit 1
fi

if ! systemctl reload nginx; then
    rollback
    exit 1
fi

echo "Deployment successful: $RELEASE_ID"
echo "Persistent database: $DATA_DIR/notes.db"
