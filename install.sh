#!/bin/bash
set -euo pipefail

# ===============================
# CONFIGURATION
# ===============================
CACHE_DIR="/etc/zivpn"
IP_FILE="$CACHE_DIR/ip.txt"
ISP_FILE="$CACHE_DIR/isp.txt"

# Create cache directory
mkdir -p "$CACHE_DIR"

# ===============================
# FETCH NETWORK INFO
# ===============================
echo "🔍 Detecting network information..."

# Try ipinfo.io first, fallback to ip-api.com
json="$(curl -4 -fsS --max-time 8 https://ipinfo.io/json 2>/dev/null || curl -4 -fsS --max-time 8 http://ip-api.com/json 2>/dev/null || true)"

# Parse JSON for IP and ISP/Org
IP="$(printf "%s" "$json" | sed -nE 's/.*"ip"[[:space:]]*:[[:space:]]*"([^"]+)".*/\1/p')"
ISP="$(printf "%s" "$json" | sed -nE 's/.*"org"[[:space:]]*:[[:space:]]*"([^"]+)".*/\1/p')"

# Fallback for ISP if 'org' is empty
if [[ -z "$ISP" ]]; then
    ISP="$(printf "%s" "$json" | sed -nE 's/.*"isp"[[:space:]]*:[[:space:]]*"([^"]+)".*/\1/p')"
fi

# Fallback for IP if empty
if [[ -z "$IP" ]]; then
    IP="$(curl -4 -fsS --max-time 5 https://ifconfig.co 2>/dev/null || echo N/A)"
fi

# Set defaults if still empty
: "${IP:=N/A}"
: "${ISP:=N/A}"

# ===============================
# SAVE INFO TO FILES
# ===============================
tmp_ip="$(mktemp)"
tmp_isp="$(mktemp)"

printf "%s\n" "$IP"  > "$tmp_ip"
printf "%s\n" "$ISP" > "$tmp_isp"

mv "$tmp_ip"  "$IP_FILE"
mv "$tmp_isp" "$ISP_FILE"
chmod 644 "$IP_FILE" "$ISP_FILE"

# ===============================
# DISPLAY INFO
# ===============================
echo "================================="
echo "IP  : $IP"
echo "ISP : $ISP"
echo "Saved:"
echo " - $IP_FILE"
echo " - $ISP_FILE"
echo "================================="
echo

# ===============================
# CONFIRMATION
# ===============================
read -r -p "Lanjutkan instalasi ZIVPN Manager? [Y/n]: " confirm
confirm="${confirm:-Y}"

if [[ ! "$confirm" =~ ^[Yy]$ ]]; then
    echo "❌ Instalasi dibatalkan oleh user."
    exit 0
fi

# ===============================
# INSTALL MANAGER
# ===============================
echo "⬇ Downloading ZIVPN Manager..."
wget -q https://raw.githubusercontent.com/ndhet/udp-zivpn/main/zivpn-manager -O /usr/local/bin/zivpn-manager
chmod +x /usr/local/bin/zivpn-manager

echo "🚀 Starting ZIVPN Manager..."
/usr/local/bin/zivpn-manager