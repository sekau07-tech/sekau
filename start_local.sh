#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"

mkdir -p data

if [[ ! -f ".env" ]]; then
  SECRET="$(python3 -c 'import secrets; print(secrets.token_hex(32))')"
  cat > .env <<EOF
TUIMET_ENV=production
TUIMET_HOST=0.0.0.0
TUIMET_PORT=8080
TUIMET_DB_PATH=./data/tuimet.db
TUIMET_TOKEN_SECRET=${SECRET}
TUIMET_TOKEN_TTL_HOURS=72
TUIMET_CORS_ORIGIN=*
EOF
  chmod 600 .env
  echo "[OK] Generated .env with random secret key (production mode, LAN enabled)."
fi

set -a
source .env
set +a

LAN_IP="$(python3 - <<'PY' 2>/dev/null || echo "YOUR_LAN_IP"
import socket
s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
s.connect(("8.8.8.8", 80))
print(s.getsockname()[0])
s.close()
PY
)"

echo "========================================"
echo "  Tuimet Logistics - Local / LAN Server"
echo "  This PC:          http://127.0.0.1:${TUIMET_PORT}/"
echo "  Phones/Same WiFi: http://${LAN_IP}:${TUIMET_PORT}/"
echo "  Admin Console:    http://${LAN_IP}:${TUIMET_PORT}/admin"
echo "  Courier App:      http://${LAN_IP}:${TUIMET_PORT}/courier"
echo "  Database:         ${TUIMET_DB_PATH}"
echo "  For internet (4G/5G): cloudflared tunnel --url http://127.0.0.1:${TUIMET_PORT}"
echo "========================================"
exec python3 backend/server.py
