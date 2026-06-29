#!/bin/bash
set -euo pipefail

# Debian 11/12 bootstrap: cleanup, base hardening, 3X-UI install, REALITY inbound

if [ "${EUID}" -ne 0 ]; then
  exit 1
fi

REBUILD_MODE="${REBUILD_MODE:-auto}"
PANEL_PORT="${PANEL_PORT:-2053}"
INBOUND_PORT="${INBOUND_PORT:-443}"
REMARK="${REMARK:-专属直连节点}"
NODE_NAME="${NODE_NAME:-专属千兆直连节点}"
DB_PATH="/etc/x-ui/x-ui.db"

has_legacy_state() {
  [ -d /usr/local/x-ui ] || \
  [ -d /usr/local/3x-ui ] || \
  [ -d /etc/xray ] || \
  [ -d /etc/v2ray ] || \
  [ -f /etc/systemd/system/x-ui.service ] || \
  [ -f /etc/systemd/system/3x-ui.service ]
}

cleanup_legacy() {
  systemctl stop x-ui 3x-ui xray v2ray tgmedia nginx apache2 ufw 2>/dev/null || true
  systemctl disable x-ui 3x-ui xray v2ray tgmedia nginx apache2 ufw 2>/dev/null || true
  rm -rf /usr/local/x-ui /usr/local/3x-ui /etc/xray /etc/v2ray /usr/local/etc/xray /etc/nginx
  rm -f /etc/systemd/system/x-ui.service /etc/systemd/system/3x-ui.service
  crontab -r 2>/dev/null || true
}

case "${REBUILD_MODE}" in
  rebuild)
    cleanup_legacy
    ;;
  clean)
    ;;
  auto)
    if has_legacy_state; then
      cleanup_legacy
    fi
    ;;
  *)
    echo "Unsupported REBUILD_MODE: ${REBUILD_MODE}" >&2
    exit 1
    ;;
esac

export DEBIAN_FRONTEND=noninteractive

apt-get autoremove --purge -y
apt-get clean -y
rm -rf /var/lib/apt/lists/*
apt-get update -y
apt-get upgrade -y
apt-get install -y curl wget git vim net-tools sudo unzip tar ufw sqlite3 openssl ca-certificates

timedatectl set-timezone Asia/Shanghai
sed -i '/net.core.default_qdisc/d' /etc/sysctl.conf
sed -i '/net.ipv4.tcp_congestion_control/d' /etc/sysctl.conf
echo "net.core.default_qdisc=fq" >> /etc/sysctl.conf
echo "net.ipv4.tcp_congestion_control=bbr" >> /etc/sysctl.conf
sysctl -p

echo "y" | ufw reset
ufw default deny incoming
ufw default allow outgoing
ufw allow ssh
ufw allow 22/tcp
ufw allow 80/tcp
ufw allow 443/tcp
ufw allow 443/udp
ufw allow "${PANEL_PORT}/tcp"
echo "y" | ufw enable

echo -e "1\ny\n" | bash <(curl -fsSL https://raw.githubusercontent.com/mzz2017/3x-ui/master/install.sh)

if [ -x /usr/local/x-ui/x-ui ]; then
  /usr/local/x-ui/x-ui setting -port "${PANEL_PORT}"
fi

XRAY_UUID="$(cat /proc/sys/kernel/random/uuid)"
X25519_KEY="$("/usr/local/x-ui/bin/xray" x25519 2>&1)"
PRIVATE_KEY="$(printf '%s\n' "${X25519_KEY}" | awk '/Private key/ {print $NF}')"
PUBLIC_KEY="$(printf '%s\n' "${X25519_KEY}" | awk '/Public key/ {print $NF}')"
SHORT_ID="$(openssl rand -hex 8)"

sleep 2

if [ ! -f "${DB_PATH}" ]; then
  echo "Missing database: ${DB_PATH}" >&2
  exit 1
fi

sqlite3 "${DB_PATH}" <<SQL
DELETE FROM inbounds WHERE tag = 'inbound_reality' OR remark = '${REMARK}';
INSERT INTO inbounds (
  user_id, up, down, total, remark, enable, uid, listen, port, protocol, settings, stream_settings, tag, sniffer
) VALUES (
  1, 0, 0, 0, '${REMARK}', 1, '${XRAY_UUID}', '0.0.0.0', ${INBOUND_PORT}, 'vless',
  '{"clients":[{"id":"${XRAY_UUID}","flow":"xtls-rprx-vision"}],"decryption":"none","fallbacks":[]}',
  '{"network":"tcp","security":"reality","realitySettings":{"show":false,"dest":"dl.google.com:443","type":"tcp","xver":0,"serverNames":["dl.google.com"],"privateKey":"${PRIVATE_KEY}","shortIds":["${SHORT_ID}"]},"tcpSettings":{"header":{"type":"none"}}}',
  'inbound_reality',
  '{"enabled":true,"destOverride":["http","tls"]}'
);
SQL

systemctl daemon-reload
systemctl enable x-ui
systemctl restart x-ui

find /var/log -type f -exec truncate -s 0 {} \; || true

SERVER_IP="$(curl -4fsSL ipv4.icanhazip.com || curl -4fsSL ifconfig.me)"
SUCCESS_URL="vless://${XRAY_UUID}@${SERVER_IP}:${INBOUND_PORT}?encryption=none&flow=xtls-rprx-vision&security=reality&sni=dl.google.com&fp=chrome&pbk=${PUBLIC_KEY}&sid=${SHORT_ID}&type=tcp&headerType=none#${NODE_NAME}"

echo "=================================================================="
echo "SUCCESS_URL=${SUCCESS_URL}"
echo "=================================================================="
