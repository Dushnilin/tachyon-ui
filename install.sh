#!/bin/bash
# РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚
# Tachyon-UI + Tachyon Core РІР‚вЂќ Р С’Р Р†РЎвЂљР С•Р СР В°РЎвЂљР С‘РЎвЂЎР ВµРЎРѓР С”Р С‘Р в„– РЎС“РЎРѓРЎвЂљР В°Р Р…Р С•Р Р†РЎвЂ°Р С‘Р С” Р Т‘Р В»РЎРЏ Linux
# Р СџР С•Р Т‘Р Т‘Р ВµРЎР‚Р В¶Р С‘Р Р†Р В°Р ВµРЎвЂљ: Ubuntu, Debian, AlmaLinux, Rocky, CentOS, Fedora, Arch
# РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚РІвЂќР‚
set -euo pipefail

INSTALL_DIR="/opt/tachyon-ui"
DATA_DIR="/opt/tachyon-ui/data"
BIN_PATH="$INSTALL_DIR/tachyon-ui"
CORE_BIN_DIR="$DATA_DIR/bin"
CORE_BIN_PATH="$CORE_BIN_DIR/tachyon-core"
SERVICE_NAME="tachyon-ui"
PANEL_PORT="${PANEL_PORT:-2053}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-.}")" 2>/dev/null && pwd || pwd)"

TACHYON_GRANT_UI=""
for arg in "$@"; do
    case "$arg" in
        --grant) TACHYON_GRANT_UI=1 ;;
        *)
            echo "Р ВРЎРѓР С—Р С•Р В»РЎРЉР В·Р С•Р Р†Р В°Р Р…Р С‘Р Вµ: sudo bash install.sh [--grant]" >&2
            exit 1
            ;;
    esac
done
if [[ -z "$TACHYON_GRANT_UI" ]]; then
    if [[ -f "/etc/systemd/system/${SERVICE_NAME}.service" ]] && grep -q "TACHYON_GRANT_UI=1" "/etc/systemd/system/${SERVICE_NAME}.service"; then
        TACHYON_GRANT_UI=1
    else
        TACHYON_GRANT_UI=0
    fi
fi

# Р В¦Р Р†Р ВµРЎвЂљР В°
RED='\033[0;31m'; GREEN='\033[0;32m'; CYAN='\033[0;36m'; YELLOW='\033[1;33m'; NC='\033[0m'
info()  { echo -e "${CYAN}[*]${NC} $*"; }
ok()    { echo -e "${GREEN}[+]${NC} $*"; }
warn()  { echo -e "${YELLOW}[!]${NC} $*"; }
err()   { echo -e "${RED}[x]${NC} $*"; exit 1; }

# РІвЂќР‚РІвЂќР‚ 1. Р СџРЎР‚Р С•Р Р†Р ВµРЎР‚Р С”Р В° Р С—РЎР‚Р В°Р Р† root Р С‘ РЎРѓР С‘РЎРѓРЎвЂљР ВµР СР Р…РЎвЂ№РЎвЂ¦ РЎС“РЎвЂљР С‘Р В»Р С‘РЎвЂљ РІвЂќР‚РІвЂќР‚
[[ $EUID -eq 0 ]] || err "Р вЂ”Р В°Р С—РЎС“РЎРѓРЎвЂљР С‘РЎвЂљР Вµ РЎС“РЎРѓРЎвЂљР В°Р Р…Р С•Р Р†РЎвЂ°Р С‘Р С” Р С•РЎвЂљ Р С‘Р СР ВµР Р…Р С‘ root: sudo bash install.sh [--grant]"

install_pkg() {
    if command -v apt-get >/dev/null 2>&1; then
        DEBIAN_FRONTEND=noninteractive apt-get update -qq && DEBIAN_FRONTEND=noninteractive apt-get install -y -qq "$@" >/dev/null
    elif command -v dnf >/dev/null 2>&1; then
        dnf install -y -q "$@" >/dev/null
    elif command -v yum >/dev/null 2>&1; then
        yum install -y -q "$@" >/dev/null
    elif command -v pacman >/dev/null 2>&1; then
        pacman -Sy --noconfirm "$@" >/dev/null
    elif command -v apk >/dev/null 2>&1; then
        apk add --no-cache "$@" >/dev/null
    fi
}

for cmd in curl openssl tar; do
    command -v "$cmd" >/dev/null 2>&1 || { info "Р Р€РЎРѓРЎвЂљР В°Р Р…Р С•Р Р†Р С”Р В° $cmd..."; install_pkg "$cmd" ca-certificates; }
done

# Р РЋР ВµРЎвЂљР ВµР Р†Р В°РЎРЏ Р Т‘Р С‘Р В°Р С–Р Р…Р С•РЎРѓРЎвЂљР С‘Р С”Р В° (MTR / traceroute) Р Т‘Р В»РЎРЏ Р Р†Р С”Р В»Р В°Р Т‘Р С”Р С‘ Р’В«Р вЂќР С‘Р В°Р С–Р Р…Р С•РЎРѓРЎвЂљР С‘Р С”Р В°Р’В» (#12)
if ! command -v mtr >/dev/null 2>&1 || ! command -v traceroute >/dev/null 2>&1; then
    info "Р Р€РЎРѓРЎвЂљР В°Р Р…Р С•Р Р†Р С”Р В° РЎС“РЎвЂљР С‘Р В»Р С‘РЎвЂљ РЎРѓР ВµРЎвЂљР ВµР Р†Р С•Р в„– Р Т‘Р С‘Р В°Р С–Р Р…Р С•РЎРѓРЎвЂљР С‘Р С”Р С‘ (mtr, traceroute)..."
    if command -v apt-get >/dev/null 2>&1; then
        install_pkg mtr-tiny traceroute || warn "Р СњР Вµ РЎС“Р Т‘Р В°Р В»Р С•РЎРѓРЎРЉ РЎС“РЎРѓРЎвЂљР В°Р Р…Р С•Р Р†Р С‘РЎвЂљРЎРЉ mtr-tiny / traceroute (Р Т‘Р С‘Р В°Р С–Р Р…Р С•РЎРѓРЎвЂљР С‘Р С”Р В° MTR Р С—Р С•РЎвЂљРЎР‚Р ВµР В±РЎС“Р ВµРЎвЂљ РЎР‚РЎС“РЎвЂЎР Р…Р С•Р в„– РЎС“РЎРѓРЎвЂљР В°Р Р…Р С•Р Р†Р С”Р С‘)"
    else
        install_pkg mtr traceroute || warn "Р СњР Вµ РЎС“Р Т‘Р В°Р В»Р С•РЎРѓРЎРЉ РЎС“РЎРѓРЎвЂљР В°Р Р…Р С•Р Р†Р С‘РЎвЂљРЎРЉ mtr / traceroute (Р Т‘Р С‘Р В°Р С–Р Р…Р С•РЎРѓРЎвЂљР С‘Р С”Р В° MTR Р С—Р С•РЎвЂљРЎР‚Р ВµР В±РЎС“Р ВµРЎвЂљ РЎР‚РЎС“РЎвЂЎР Р…Р С•Р в„– РЎС“РЎРѓРЎвЂљР В°Р Р…Р С•Р Р†Р С”Р С‘)"
    fi
fi

# РІвЂќР‚РІвЂќР‚ 2. Р С›Р С—РЎвЂљР С‘Р СР С‘Р В·Р В°РЎвЂ Р С‘РЎРЏ РЎРѓР ВµРЎвЂљР ВµР Р†Р С•Р С–Р С• РЎРѓРЎвЂљР ВµР С”Р В° РЎРЏР Т‘РЎР‚Р В° Linux (BBR + Р В±РЎС“РЎвЂћР ВµРЎР‚РЎвЂ№ QUIC/UDP) РІвЂќР‚РІвЂќР‚
info "Р СњР В°РЎРѓРЎвЂљРЎР‚Р С•Р в„–Р С”Р В° РЎРѓР ВµРЎвЂљР ВµР Р†РЎвЂ№РЎвЂ¦ Р С—Р В°РЎР‚Р В°Р СР ВµРЎвЂљРЎР‚Р С•Р Р† РЎРЏР Т‘РЎР‚Р В° (TCP BBR, QUIC/UDP buffers, forwarding)..."
cat > /etc/sysctl.d/99-tachyon.conf <<'EOF'
fs.file-max = 1048576
net.core.default_qdisc = fq
net.ipv4.tcp_congestion_control = bbr
net.core.rmem_max = 26214400
net.core.wmem_max = 26214400
net.core.rmem_default = 2097152
net.core.wmem_default = 2097152
net.core.netdev_max_backlog = 16384
net.ipv4.tcp_fastopen = 3
net.ipv4.ip_forward = 1
net.ipv6.conf.all.forwarding = 1
net.ipv6.bindv6only = 0
EOF
sysctl --system >/dev/null 2>&1 || true
ok "Р СџР В°РЎР‚Р В°Р СР ВµРЎвЂљРЎР‚РЎвЂ№ РЎРЏР Т‘РЎР‚Р В° Р С—РЎР‚Р С‘Р СР ВµР Р…Р ВµР Р…РЎвЂ№"

# РІвЂќР‚РІвЂќР‚ 3. Р С›Р С—РЎР‚Р ВµР Т‘Р ВµР В»Р ВµР Р…Р С‘Р Вµ Р Р†Р Р…Р ВµРЎв‚¬Р Р…Р ВµР С–Р С• IP РЎРѓР ВµРЎР‚Р Р†Р ВµРЎР‚Р В° РІвЂќР‚РІвЂќР‚
PUBLIC_IP="${PUBLIC_IP:-}"
if [[ -z "$PUBLIC_IP" ]]; then
    PUBLIC_IP=$(curl -4 -fsSL --max-time 4 https://api.ipify.org 2>/dev/null \
        || curl -4 -fsSL --max-time 4 https://ifconfig.me 2>/dev/null \
        || curl -6 -fsSL --max-time 4 https://api64.ipify.org 2>/dev/null \
        || curl -6 -fsSL --max-time 4 https://ifconfig.me 2>/dev/null \
        || hostname -I 2>/dev/null | awk '{print $1}' \
        || echo "127.0.0.1")
fi
DISPLAY_HOST="$PUBLIC_IP"
if [[ "$PUBLIC_IP" == *:* ]]; then
    DISPLAY_HOST="[${PUBLIC_IP}]"
fi
info "Р вЂ™Р Р…Р ВµРЎв‚¬Р Р…Р С‘Р в„– IP РЎРѓР ВµРЎР‚Р Р†Р ВµРЎР‚Р В°: $PUBLIC_IP"

SERVER_COUNTRY="${SERVER_COUNTRY:-}"
if [[ -z "$SERVER_COUNTRY" ]]; then
    RAW_CC=$(curl -4 -fsSL --max-time 3 https://ipinfo.io/country 2>/dev/null \
        || curl -4 -fsSL --max-time 3 https://ifconfig.co/country-iso 2>/dev/null \
        || true)
    RAW_CC=$(printf '%s' "$RAW_CC" | tr -d '[:space:]' | tr '[:lower:]' '[:upper:]')
    if [[ "$RAW_CC" =~ ^[A-Z]{2}$ ]]; then
        SERVER_COUNTRY="$RAW_CC"
    fi
fi
if [[ -n "$SERVER_COUNTRY" ]]; then
    info "Р вЂєР С•Р С”Р В°РЎвЂ Р С‘РЎРЏ РЎРѓР ВµРЎР‚Р Р†Р ВµРЎР‚Р В° (ISO): $SERVER_COUNTRY"
fi

# РІвЂќР‚РІвЂќР‚ 4. Р вЂњР ВµР Р…Р ВµРЎР‚Р В°РЎвЂ Р С‘РЎРЏ Р С—Р В°РЎР‚Р С•Р В»РЎРЏ Р В°Р Т‘Р СР С‘Р Р…Р С‘РЎРѓРЎвЂљРЎР‚Р В°РЎвЂљР С•РЎР‚Р В° (Р Т‘Р В»РЎРЏ Р Р…Р С•Р Р†Р С•Р в„– РЎС“РЎРѓРЎвЂљР В°Р Р…Р С•Р Р†Р С”Р С‘) РІвЂќР‚РІвЂќР‚
IS_FRESH_INSTALL=0
if [[ ! -f "$DATA_DIR/tachyon-ui.yaml" && ! -f "$DATA_DIR/tachyon-ui.json" ]]; then
    IS_FRESH_INSTALL=1
fi
ADMIN_PASS="${ADMIN_PASS:-$(openssl rand -hex 8)}"

# РІвЂќР‚РІвЂќР‚ 5. Р РЋР С•Р В·Р Т‘Р В°Р Р…Р С‘Р Вµ Р С”Р В°РЎвЂљР В°Р В»Р С•Р С–Р С•Р Р† Р С‘ РЎС“РЎРѓРЎвЂљР В°Р Р…Р С•Р Р†Р С”Р В° Р В±Р С‘Р Р…Р В°РЎР‚Р Р…РЎвЂ№РЎвЂ¦ РЎвЂћР В°Р в„–Р В»Р С•Р Р† РІвЂќР‚РІвЂќР‚
mkdir -p "$INSTALL_DIR" "$DATA_DIR" "$CORE_BIN_DIR"

systemctl stop "${SERVICE_NAME}" 2>/dev/null || true

if [[ -f "$SCRIPT_DIR/tachyon-ui" ]]; then
    cp -f "$SCRIPT_DIR/tachyon-ui" "$BIN_PATH"
    chmod +x "$BIN_PATH"
    ok "Р Р€РЎРѓРЎвЂљР В°Р Р…Р С•Р Р†Р В»Р ВµР Р… Р В±Р С‘Р Р…Р В°РЎР‚Р Р…РЎвЂ№Р в„– РЎвЂћР В°Р в„–Р В» Р С—Р В°Р Р…Р ВµР В»Р С‘: $BIN_PATH"
elif [[ -f "./tachyon-ui" ]]; then
    cp -f "./tachyon-ui" "$BIN_PATH"
    chmod +x "$BIN_PATH"
    ok "Р Р€РЎРѓРЎвЂљР В°Р Р…Р С•Р Р†Р В»Р ВµР Р… Р В±Р С‘Р Р…Р В°РЎР‚Р Р…РЎвЂ№Р в„– РЎвЂћР В°Р в„–Р В» Р С—Р В°Р Р…Р ВµР В»Р С‘: $BIN_PATH"
else
    case "$(uname -m)" in
        aarch64|arm64) UI_ARCH="arm64" ;;
        x86_64|amd64)  UI_ARCH="amd64" ;;
        *)             err "Р СњР ВµР С—Р С•Р Т‘Р Т‘Р ВµРЎР‚Р В¶Р С‘Р Р†Р В°Р ВµР СР В°РЎРЏ Р В°РЎР‚РЎвЂ¦Р С‘РЎвЂљР ВµР С”РЎвЂљРЎС“РЎР‚Р В° Р Т‘Р В»РЎРЏ Р В°Р Р†РЎвЂљР С•Р В·Р В°Р С–РЎР‚РЎС“Р В·Р С”Р С‘ tachyon-ui: $(uname -m). Р РЋР С•Р В±Р ВµРЎР‚Р С‘РЎвЂљР Вµ Р В±Р С‘Р Р…Р В°РЎР‚Р Р…Р С‘Р С” Р Р†РЎР‚РЎС“РЎвЂЎР Р…РЎС“РЎР‹." ;;
    esac
    if [[ -n "${TACHYON_UI_VERSION:-}" ]]; then
        UI_URL="https://github.com/Dushnilin/tachyon-ui/releases/download/${TACHYON_UI_VERSION}/tachyon-ui-linux-${UI_ARCH}.tar.gz"
    else
        UI_URL="https://github.com/Dushnilin/tachyon-ui/releases/latest/download/tachyon-ui-linux-${UI_ARCH}.tar.gz"
    fi
    info "Р вЂР С‘Р Р…Р В°РЎР‚Р Р…РЎвЂ№Р в„– РЎвЂћР В°Р в„–Р В» tachyon-ui Р Р…Р Вµ Р Р…Р В°Р в„–Р Т‘Р ВµР Р… Р В»Р С•Р С”Р В°Р В»РЎРЉР Р…Р С•; Р В·Р В°Р С–РЎР‚РЎС“Р В·Р С”Р В° (${UI_ARCH}) РЎРѓ GitHub Releases..."
    TMPUI_DIR=$(mktemp -d)
    if curl -fsSL --retry 3 --connect-timeout 15 "$UI_URL" -o "$TMPUI_DIR/ui.tar.gz" \
        && { tar --no-same-owner --no-same-permissions -xzf "$TMPUI_DIR/ui.tar.gz" -C "$TMPUI_DIR" 2>/dev/null || tar -oxzf "$TMPUI_DIR/ui.tar.gz" -C "$TMPUI_DIR"; }; then
        UI_BIN=$(find "$TMPUI_DIR" -type f -name "tachyon-ui" | head -1)
        if [[ -n "$UI_BIN" ]]; then
            cp -f "$UI_BIN" "$BIN_PATH"
            chmod 0755 "$BIN_PATH"
            rm -rf "$TMPUI_DIR"
            ok "Р Р€РЎРѓРЎвЂљР В°Р Р…Р С•Р Р†Р В»Р ВµР Р… Р В±Р С‘Р Р…Р В°РЎР‚Р Р…РЎвЂ№Р в„– РЎвЂћР В°Р в„–Р В» Р С—Р В°Р Р…Р ВµР В»Р С‘ Р С‘Р В· GitHub Releases: $BIN_PATH"
        else
            rm -rf "$TMPUI_DIR"
            err "Р вЂР С‘Р Р…Р В°РЎР‚Р Р…РЎвЂ№Р в„– РЎвЂћР В°Р в„–Р В» tachyon-ui Р Р…Р Вµ Р Р…Р В°Р в„–Р Т‘Р ВµР Р… Р Р† Р В°РЎР‚РЎвЂ¦Р С‘Р Р†Р Вµ (${UI_URL}). Р В Р В°РЎРѓР С—Р В°Р С”РЎС“Р в„–РЎвЂљР Вµ Р В°РЎР‚РЎвЂ¦Р С‘Р Р† РЎР‚Р ВµР В»Р С‘Р В·Р В° Р С‘ Р В·Р В°Р С—РЎС“РЎРѓРЎвЂљР С‘РЎвЂљР Вµ: sudo bash install.sh [--grant]"
        fi
    else
        rm -rf "$TMPUI_DIR"
        err "Р СњР Вµ РЎС“Р Т‘Р В°Р В»Р С•РЎРѓРЎРЉ РЎРѓР С”Р В°РЎвЂЎР В°РЎвЂљРЎРЉ tachyon-ui (${UI_URL}). Р СџРЎР‚Р С•Р Р†Р ВµРЎР‚РЎРЉРЎвЂљР Вµ Р Т‘Р С•РЎРѓРЎвЂљРЎС“Р С— Р С” GitHub Р С‘Р В»Р С‘ РЎР‚Р В°РЎРѓР С—Р В°Р С”РЎС“Р в„–РЎвЂљР Вµ Р В°РЎР‚РЎвЂ¦Р С‘Р Р† РЎР‚Р ВµР В»Р С‘Р В·Р В° Р С‘ Р В·Р В°Р С—РЎС“РЎРѓРЎвЂљР С‘РЎвЂљР Вµ: sudo bash install.sh [--grant]"
    fi
fi

if [[ -f "$SCRIPT_DIR/tachyon-core" ]]; then
    cp -f "$SCRIPT_DIR/tachyon-core" "$CORE_BIN_PATH"
    chmod +x "$CORE_BIN_PATH"
    ok "Р Р€РЎРѓРЎвЂљР В°Р Р…Р С•Р Р†Р В»Р ВµР Р…Р С• РЎРЏР Т‘РЎР‚Р С• tachyon-core Р С‘Р В· Р В°РЎР‚РЎвЂ¦Р С‘Р Р†Р В°: $CORE_BIN_PATH"
elif [[ -f "$SCRIPT_DIR/bin/tachyon-core" ]]; then
    cp -f "$SCRIPT_DIR/bin/tachyon-core" "$CORE_BIN_PATH"
    chmod +x "$CORE_BIN_PATH"
    ok "Р Р€РЎРѓРЎвЂљР В°Р Р…Р С•Р Р†Р В»Р ВµР Р…Р С• РЎРЏР Т‘РЎР‚Р С• tachyon-core Р С‘Р В· Р В°РЎР‚РЎвЂ¦Р С‘Р Р†Р В°: $CORE_BIN_PATH"
else
    info "Р вЂ”Р В°Р С–РЎР‚РЎС“Р В·Р С”Р В° Р С—Р С•РЎРѓР В»Р ВµР Т‘Р Р…Р ВµР С–Р С• РЎР‚Р ВµР В»Р С‘Р В·Р В° tachyon-core..."
    case "$(uname -m)" in
        aarch64|arm64) CORE_ARCH="aarch64"; CORE_ALT="" ;;
        armv7*)        CORE_ARCH="armv7"; CORE_ALT="" ;;
        riscv64)       CORE_ARCH="riscv64"; CORE_ALT="" ;;
        *)             CORE_ARCH="x86_64"; CORE_ALT="linux-amd64" ;;
    esac
    REL_JSON=$(curl -sL "https://api.github.com/repos/Dushnilin/tachyon-core/releases/latest" || true)
    LATEST_URL=$(printf '%s' "$REL_JSON" \
        | grep -o "\"browser_download_url\": *\"[^\"]*tachyon-core-${CORE_ARCH}-v[^\"]*\\.tar\\.gz\"" \
        | head -1 | cut -d'"' -f4 || true)
    if [[ -z "$LATEST_URL" && -n "$CORE_ALT" ]]; then
        LATEST_URL=$(printf '%s' "$REL_JSON" \
            | grep -o "\"browser_download_url\": *\"[^\"]*tachyon-core-${CORE_ALT}-v[^\"]*\\.tar\\.gz\"" \
            | head -1 | cut -d'"' -f4 || true)
    fi
    if [[ -n "$LATEST_URL" ]]; then
        TMPCORE=$(mktemp)
        curl -sL "$LATEST_URL" -o "$TMPCORE"
        if tar -tzf "$TMPCORE" >/dev/null 2>&1; then
            TMPDIR=$(mktemp -d)
            tar --no-same-owner --no-same-permissions -xzf "$TMPCORE" -C "$TMPDIR" 2>/dev/null \
                || tar -oxzf "$TMPCORE" -C "$TMPDIR"
            CORE_FILE=$(find "$TMPDIR" -type f -name "tachyon-core*" | head -1)
            [[ -n "$CORE_FILE" ]] && cp -f "$CORE_FILE" "$CORE_BIN_PATH"
            rm -rf "$TMPDIR"
        else
            cp -f "$TMPCORE" "$CORE_BIN_PATH"
        fi
        rm -f "$TMPCORE"
        chmod +x "$CORE_BIN_PATH"
        ok "tachyon-core Р В·Р В°Р С–РЎР‚РЎС“Р В¶Р ВµР Р…"
    else
        warn "Р СњР Вµ РЎС“Р Т‘Р В°Р В»Р С•РЎРѓРЎРЉ РЎРѓР С”Р В°РЎвЂЎР В°РЎвЂљРЎРЉ tachyon-core Р В°Р Р†РЎвЂљР С•Р СР В°РЎвЂљР С‘РЎвЂЎР ВµРЎРѓР С”Р С‘; Р С—Р С•Р СР ВµРЎРѓРЎвЂљР С‘РЎвЂљР Вµ Р ВµР С–Р С• Р Р† $CORE_BIN_PATH"
    fi
fi

# РІвЂќР‚РІвЂќР‚ 6. Р вЂњР ВµР Р…Р ВµРЎР‚Р В°РЎвЂ Р С‘РЎРЏ TLS-РЎРѓР ВµРЎР‚РЎвЂљР С‘РЎвЂћР С‘Р С”Р В°РЎвЂљР В° Р Т‘Р В»РЎРЏ QUIC/TLS Р С—РЎР‚Р С•РЎвЂљР С•Р С”Р С•Р В»Р С•Р Р† (Hysteria2, TUIC, Trojan, AnyTLS) РІвЂќР‚РІвЂќР‚
if [[ ! -f "$DATA_DIR/cert.pem" || ! -f "$DATA_DIR/key.pem" ]]; then
    info "Р вЂњР ВµР Р…Р ВµРЎР‚Р В°РЎвЂ Р С‘РЎРЏ ECDSA P-256 TLS-РЎРѓР ВµРЎР‚РЎвЂљР С‘РЎвЂћР С‘Р С”Р В°РЎвЂљР В° ($DATA_DIR/cert.pem)..."
    openssl req -x509 -newkey ec -pkeyopt ec_paramgen_curve:prime256v1 \
        -days 3650 -nodes \
        -keyout "$DATA_DIR/key.pem" \
        -out "$DATA_DIR/cert.pem" \
        -subj "/CN=www.bing.com" >/dev/null 2>&1
    chmod 600 "$DATA_DIR/key.pem"
    chmod 644 "$DATA_DIR/cert.pem"
    ok "TLS-РЎРѓР ВµРЎР‚РЎвЂљР С‘РЎвЂћР С‘Р С”Р В°РЎвЂљ РЎРѓР С–Р ВµР Р…Р ВµРЎР‚Р С‘РЎР‚Р С•Р Р†Р В°Р Р…"
fi

# РІвЂќР‚РІвЂќР‚ 7. Р РЋР С•Р В·Р Т‘Р В°Р Р…Р С‘Р Вµ Р С‘ Р В·Р В°Р С—РЎС“РЎРѓР С” РЎРѓР В»РЎС“Р В¶Р В±РЎвЂ№ systemd РІвЂќР‚РІвЂќР‚
cat > "/etc/systemd/system/${SERVICE_NAME}.service" <<EOF
[Unit]
Description=Tachyon-UI Control Panel & Core Manager
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
WorkingDirectory=${INSTALL_DIR}
ExecStart=${BIN_PATH} ${DATA_DIR}
Restart=always
RestartSec=3
LimitNOFILE=1048576
AmbientCapabilities=CAP_NET_ADMIN CAP_NET_BIND_SERVICE CAP_NET_RAW
Environment=RUST_LOG=info

[Install]
WantedBy=multi-user.target
EOF
if [[ "$TACHYON_GRANT_UI" == "1" ]]; then
    sed -i '/^Environment=RUST_LOG=info$/a Environment=TACHYON_GRANT_UI=1' "/etc/systemd/system/${SERVICE_NAME}.service"
fi

# РІвЂќР‚РІвЂќР‚ 8. Р СџР ВµРЎР‚Р Р†Р С‘РЎвЂЎР Р…Р В°РЎРЏ Р Р…Р В°РЎРѓРЎвЂљРЎР‚Р С•Р в„–Р С”Р В° Р С—Р В°РЎР‚Р С•Р В»РЎРЏ, Р Р†Р Р…Р ВµРЎв‚¬Р Р…Р ВµР С–Р С• IP Р С‘ Р В·Р В°Р С—РЎС“РЎРѓР С” РЎРѓР В»РЎС“Р В¶Р В±РЎвЂ№ РІвЂќР‚РІвЂќР‚
if [[ "$IS_FRESH_INSTALL" -eq 1 ]]; then
    TACHYON_ADMIN_USER="admin" \
    TACHYON_ADMIN_PASS="$ADMIN_PASS" \
    TACHYON_LISTEN_PORT="$PANEL_PORT" \
    TACHYON_PUBLIC_HOST="$PUBLIC_IP" \
    TACHYON_CORE_BIN="$CORE_BIN_PATH" \
    TACHYON_SERVER_COUNTRY="$SERVER_COUNTRY" \
    "$BIN_PATH" --reset-creds "$DATA_DIR" \
        && ok "Р Р€РЎРѓРЎвЂљР В°Р Р…Р С•Р Р†Р В»Р ВµР Р… Р С—Р В°РЎР‚Р С•Р В»РЎРЉ Р В°Р Т‘Р СР С‘Р Р…Р С‘РЎРѓРЎвЂљРЎР‚Р В°РЎвЂљР С•РЎР‚Р В° Р С‘ Р Р†Р Р…Р ВµРЎв‚¬Р Р…Р С‘Р в„– IP ($PUBLIC_IP)" \
        || warn "Р СњР Вµ РЎС“Р Т‘Р В°Р В»Р С•РЎРѓРЎРЉ Р С—РЎР‚Р С‘Р СР ВµР Р…Р С‘РЎвЂљРЎРЉ Р С—Р ВµРЎР‚Р Р†Р С‘РЎвЂЎР Р…РЎвЂ№Р Вµ Р Р…Р В°РЎРѓРЎвЂљРЎР‚Р С•Р в„–Р С”Р С‘ РЎвЂЎР ВµРЎР‚Р ВµР В· --reset-creds"
fi

if command -v nginx >/dev/null 2>&1; then
    NGINX_USER=""
    if [[ -f /etc/nginx/nginx.conf ]]; then
        NGINX_USER=$(awk '/^[[:space:]]*user[[:space:]]+/{sub(/;.*/, "", $2); print $2; exit}' /etc/nginx/nginx.conf 2>/dev/null || true)
    fi
    if [[ -z "$NGINX_USER" ]]; then
        NGINX_USER=$(nginx -V 2>&1 | tr ' ' '\n' | sed -n 's/^--user=//p' | head -n1 || true)
    fi
    if [[ -z "$NGINX_USER" ]]; then
        for cand in nginx www-data; do
            if id "$cand" >/dev/null 2>&1; then
                NGINX_USER="$cand"
                break
            fi
        done
    fi
    mkdir -p /var/cache/nginx/{client_temp,proxy_temp,fastcgi_temp,uwsgi_temp,scgi_temp} /var/log/nginx 2>/dev/null || true
    if [[ -n "$NGINX_USER" ]] && id "$NGINX_USER" >/dev/null 2>&1; then
        chown -R "$NGINX_USER" /var/cache/nginx 2>/dev/null || true
    fi
fi

systemctl daemon-reload
systemctl enable "${SERVICE_NAME}" >/dev/null 2>&1
info "Р вЂ”Р В°Р С—РЎС“РЎРѓР С” РЎРѓР В»РЎС“Р В¶Р В±РЎвЂ№ ${SERVICE_NAME}..."
systemctl start "${SERVICE_NAME}"

# Р вЂ“Р Т‘РЎвЂР С Р С–Р С•РЎвЂљР С•Р Р†Р Р…Р С•РЎРѓРЎвЂљР С‘ HTTP-РЎРѓР ВµРЎР‚Р Р†Р ВµРЎР‚Р В° Р С—Р В°Р Р…Р ВµР В»Р С‘
PANEL_READY=0
PANEL_LOCAL_HOST="127.0.0.1"
for _ in {1..15}; do
    if curl -fsS "http://127.0.0.1:${PANEL_PORT}/" >/dev/null 2>&1; then
        PANEL_READY=1
        PANEL_LOCAL_HOST="127.0.0.1"
        break
    elif curl -fsS -g "http://[::1]:${PANEL_PORT}/" >/dev/null 2>&1; then
        PANEL_READY=1
        PANEL_LOCAL_HOST="[::1]"
        break
    fi
    sleep 1
done

if [[ "$IS_FRESH_INSTALL" -eq 1 && "$PANEL_READY" -eq 1 ]]; then
    LOGIN_JSON=$(printf '{"username":"admin","password":"%s"}' "$ADMIN_PASS")
    LOGIN_RESP=$(curl -s -g "http://${PANEL_LOCAL_HOST}:${PANEL_PORT}/api/login" \
        -H "Content-Type: application/json" \
        -d "$LOGIN_JSON" || true)
    TOKEN=$(echo "$LOGIN_RESP" | grep -o '"token":"[^"]*"' | cut -d'"' -f4 || true)
    if [[ -n "$TOKEN" ]]; then
        curl -s -g "http://${PANEL_LOCAL_HOST}:${PANEL_PORT}/api/core/apply" \
            -X POST \
            -H "Cookie: sid=$TOKEN" >/dev/null || true
        ok "Р СџРЎР‚Р С•Р Р†Р ВµРЎР‚Р С”Р В° Р Р†РЎвЂ¦Р С•Р Т‘Р В° РЎРѓ Р Р…Р С•Р Р†РЎвЂ№Р С Р С—Р В°РЎР‚Р С•Р В»Р ВµР С Р С—РЎР‚Р С•Р в„–Р Т‘Р ВµР Р…Р В°"
    else
        warn "Р С’Р Р†РЎвЂљР С•Р С—РЎР‚Р С•Р Р†Р ВµРЎР‚Р С”Р В° Р Р†РЎвЂ¦Р С•Р Т‘Р В° /api/login Р Р…Р Вµ Р Р†Р ВµРЎР‚Р Р…РЎС“Р В»Р В° РЎвЂљР С•Р С”Р ВµР Р…; Р С—РЎР‚Р С‘ Р Р…Р ВµР С•Р В±РЎвЂ¦Р С•Р Т‘Р С‘Р СР С•РЎРѓРЎвЂљР С‘ Р Р†РЎвЂ№Р С—Р С•Р В»Р Р…Р С‘РЎвЂљР Вµ: tachyon-panel reset-pass"
    fi
fi

# РІвЂќР‚РІвЂќР‚ 9. Р С’Р Р†РЎвЂљР С•Р СР В°РЎвЂљР С‘РЎвЂЎР ВµРЎРѓР С”Р С•Р Вµ Р С•РЎвЂљР С”РЎР‚РЎвЂ№РЎвЂљР С‘Р Вµ Р Р†РЎРѓР ВµРЎвЂ¦ Р С—Р С•РЎР‚РЎвЂљР С•Р Р† Р Р† Р СР ВµР В¶РЎРѓР ВµРЎвЂљР ВµР Р†Р С•Р С РЎРЊР С”РЎР‚Р В°Р Р…Р Вµ (UFW / firewalld / nftables / iptables) РІвЂќР‚РІвЂќР‚
OPEN_WEB_PORTS="${OPEN_WEB_PORTS:-0}"
info "Р С›РЎвЂљР С”РЎР‚РЎвЂ№РЎвЂљР С‘Р Вµ Р С—Р С•РЎР‚РЎвЂљР С•Р Р† Р С—Р В°Р Р…Р ВµР В»Р С‘ (${PANEL_PORT}/tcp) Р С‘ Р Р†РЎРѓР ВµРЎвЂ¦ Р С—РЎР‚Р С•РЎвЂљР С•Р С”Р С•Р В»Р С•Р Р† (8441-8472/tcp+udp)..."

# Р ВР В·Р Р†Р В»Р ВµР С”Р В°Р ВµР С Р Р†РЎРѓР Вµ Р Р…Р В°РЎРѓРЎвЂљРЎР‚Р С•Р ВµР Р…Р Р…РЎвЂ№Р Вµ Р С—Р С•РЎР‚РЎвЂљРЎвЂ№ Р С‘Р Р…Р В±Р В°РЎС“Р Р…Р Т‘Р С•Р Р† Р С‘ Р С•Р С—РЎвЂ Р С‘Р С•Р Р…Р В°Р В»РЎРЉР Р…РЎвЂ№Р Вµ web-Р С—Р С•РЎР‚РЎвЂљРЎвЂ№ (80/443) Р С‘Р В· tachyon-ui.yaml / tachyon-ui.json
resolve_panel_cfg_file() {
    if [[ -f "$DATA_DIR/tachyon-ui.yaml" ]]; then
        echo "$DATA_DIR/tachyon-ui.yaml"
    elif [[ -f "$DATA_DIR/tachyon-ui.json" ]]; then
        echo "$DATA_DIR/tachyon-ui.json"
    else
        echo "$DATA_DIR/tachyon-ui.yaml"
    fi
}

extract_public_inbound_ports() {
    local cfg="$1"
    if command -v python3 >/dev/null 2>&1; then
        python3 - "$cfg" <<'PYEOF' 2>/dev/null || true
import json, re, sys
raw = open(sys.argv[1], "r", encoding="utf-8", errors="ignore").read()
ports = set()
if raw.lstrip().startswith("{"):
    try:
        data = json.loads(raw)
    except Exception:
        sys.exit(0)
    inbounds = data.get("inbounds") or []
else:
    data = None
    try:
        import yaml
        data = yaml.safe_load(raw)
    except Exception:
        data = None
    if isinstance(data, dict):
        panel_inb = (data.get("panel") or {}).get("inbounds")
        inbounds = panel_inb if isinstance(panel_inb, list) else (data.get("listeners") or [])
    else:
        inbounds = []
        section = None
        cur = None
        for line in raw.splitlines():
            if not line.strip() or line.lstrip().startswith("#"):
                continue
            indent = len(line) - len(line.lstrip(" "))
            s = line.strip()
            if indent == 0 and s.endswith(":"):
                section = s[:-1]
                cur = None
                continue
            if section == "listeners":
                if indent == 2 and s.startswith("- "):
                    if cur:
                        inbounds.append(cur)
                    cur = {}
                    s = s[2:].strip()
                elif cur is None:
                    continue
                if ":" in s:
                    k, v = s.split(":", 1)
                    v = v.strip().strip('"').strip("'")
                    if k.strip() == "port" and v.isdigit():
                        cur["port"] = int(v)
                    else:
                        cur[k.strip()] = v
        if cur:
            inbounds.append(cur)
for inb in inbounds:
    if not isinstance(inb, dict) or not inb.get("enabled", True):
        continue
    proto = str(inb.get("protocol") or inb.get("type") or "").strip().lower()
    if proto == "cloudflared":
        continue
    listen = str(inb.get("listen") or "").strip().lower()
    if listen in ("127.0.0.1", "::1", "localhost", "[::1]") or listen.startswith("127."):
        continue
    if proto in ("mixed", "socks", "http") and "clients" in inb:
        clients = inb.get("clients") or []
        if not any(isinstance(c, dict) and c.get("enabled", True) for c in clients):
            continue
    p = inb.get("port") or inb.get("listen_port") or 0
    if isinstance(p, int) and p > 0:
        ports.add(p)
    elif isinstance(p, str) and p.isdigit() and int(p) > 0:
        ports.add(int(p))
for p in sorted(ports):
    print(p)
PYEOF
    elif command -v jq >/dev/null 2>&1 && head -c 64 "$cfg" | grep -q '{'; then
        jq -r '
            (.inbounds // [])[]
            | select((.enabled // true) == true)
            | (.protocol // "" | ascii_downcase) as $pr
            | select($pr != "cloudflared")
            | (.listen // "" | ascii_downcase) as $ls
            | select(($ls != "127.0.0.1") and ($ls != "::1") and ($ls != "localhost") and ($ls != "[::1]") and (($ls | startswith("127.")) | not))
            | select((["mixed", "socks", "http"] | index($pr)) == null or ((.clients // []) | any((.enabled // true) == true)))
            | .port // 0 | select(. > 0)
        ' "$cfg" 2>/dev/null | sort -nu || true
    else
        grep -E -o '("\"port\": *|^[[:space:]]*port: *)[0-9]+' "$cfg" | awk -F: '{gsub(/ /,"",$2); if ($2 != 10808 && $2 != 10809 && $2 != 10810) print $2}' | sort -nu
    fi
}

INB_PORTS=()
WEB_PORTS=()
PANEL_CFG_FILE="$(resolve_panel_cfg_file)"
if [[ -f "$PANEL_CFG_FILE" ]]; then
    while IFS= read -r p; do
        [[ -n "$p" && "$p" -gt 0 ]] && INB_PORTS+=("$p")
    done < <(extract_public_inbound_ports "$PANEL_CFG_FILE")

    CFG_HTTP_PORT=$(grep -E -o '("web_http_port": *|^[[:space:]]*web_http_port: *)[0-9]+' "$PANEL_CFG_FILE" 2>/dev/null | head -1 | awk -F: '{gsub(/ /,"",$2); print $2}' || true)
    CFG_HTTPS_PORT=$(grep -E -o '("web_https_port": *|^[[:space:]]*web_https_port: *)[0-9]+' "$PANEL_CFG_FILE" 2>/dev/null | head -1 | awk -F: '{gsub(/ /,"",$2); print $2}' || true)
    CFG_HTTPS_BIND=$(grep -E -o '("web_https_bind_addr": *"[^"]*"|^[[:space:]]*web_https_bind_addr: *[^\n#]+)' "$PANEL_CFG_FILE" 2>/dev/null | head -1 | sed -E 's/.*:[[:space:]]*"?([^"# ]*)"?.*/\1/' || true)
    if [[ "${CFG_HTTP_PORT:-}" =~ ^[0-9]+$ && "${CFG_HTTP_PORT}" -gt 0 && "${CFG_HTTP_PORT}" -ne "${PANEL_PORT}" ]]; then
        WEB_PORTS+=("${CFG_HTTP_PORT}")
    fi
    if [[ "${CFG_HTTPS_PORT:-}" =~ ^[0-9]+$ && "${CFG_HTTPS_PORT}" -gt 0 && "${CFG_HTTPS_PORT}" -ne "${PANEL_PORT}" ]]; then
        if [[ "${CFG_HTTPS_BIND:-}" != "127.0.0.1" && "${CFG_HTTPS_BIND:-}" != "::1" && "${CFG_HTTPS_BIND:-}" != "localhost" ]]; then
            WEB_PORTS+=("${CFG_HTTPS_PORT}")
        fi
    fi
fi

if [[ "${OPEN_WEB_PORTS}" == "1" || "${OPEN_WEB_PORTS,,}" == "true" || "${OPEN_WEB_PORTS,,}" == "yes" ]]; then
    for wp in 80 443; do
        if [[ "$wp" -ne "${PANEL_PORT}" ]] && [[ ! " ${WEB_PORTS[*]-} " =~ " ${wp} " ]]; then
            WEB_PORTS+=("$wp")
        fi
    done
fi

open_firewall_ports() {
    # 1) UFW
    if command -v ufw >/dev/null 2>&1; then
        if ufw status 2>/dev/null | grep -qi "Status: active"; then
            while IFS= read -r rule_num; do
                [[ "$rule_num" =~ ^[0-9]+$ ]] && ufw --force delete "$rule_num" >/dev/null 2>&1 || true
            done < <(ufw status numbered 2>/dev/null \
                | awk '/^\[[ \t]*[0-9]+\][ \t]+10808:10810\/(tcp|udp)([ \t]+\(v6\))?[ \t]+ALLOW([ \t]+IN)?[ \t]+Anywhere([ \t]+\(v6\))?[ \t]+#[ \t]*tachyon-ui:managed[ \t]*$/ {
                    sub(/^\[[ \t]*/, ""); sub(/\].*$/, ""); print
                }' | sort -rn)
            ufw allow "${PANEL_PORT}/tcp" comment "Tachyon-UI Panel" >/dev/null 2>&1 || true
            ufw allow 8441:8472/tcp comment "Tachyon Inbounds TCP" >/dev/null 2>&1 || true
            ufw allow 8441:8472/udp comment "Tachyon Inbounds UDP" >/dev/null 2>&1 || true
            for p in ${INB_PORTS[@]+"${INB_PORTS[@]}"}; do
                if [[ "$p" -lt 8441 || "$p" -gt 8472 ]]; then
                    ufw allow "${p}/tcp" >/dev/null 2>&1 || true
                    ufw allow "${p}/udp" >/dev/null 2>&1 || true
                fi
            done
            for wp in ${WEB_PORTS[@]+"${WEB_PORTS[@]}"}; do
                ufw allow "${wp}/tcp" comment "Tachyon Web HTTP/HTTPS" >/dev/null 2>&1 || true
            done
            ok "UFW: Р С—Р С•РЎР‚РЎвЂљРЎвЂ№ ${PANEL_PORT}/tcp Р С‘ 8441:8472 (TCP/UDP) Р С•РЎвЂљР С”РЎР‚РЎвЂ№РЎвЂљРЎвЂ№"
            [[ ${#WEB_PORTS[@]} -gt 0 ]] && ok "UFW: web-Р С—Р С•РЎР‚РЎвЂљРЎвЂ№ (${WEB_PORTS[*]})/tcp Р С•РЎвЂљР С”РЎР‚РЎвЂ№РЎвЂљРЎвЂ№"
        fi
    fi

    # 2) firewalld
    if command -v firewall-cmd >/dev/null 2>&1; then
        if firewall-cmd --state >/dev/null 2>&1; then
            firewall-cmd --permanent --add-port="${PANEL_PORT}/tcp" >/dev/null 2>&1 || true
            firewall-cmd --permanent --add-port=8441-8472/tcp >/dev/null 2>&1 || true
            firewall-cmd --permanent --add-port=8441-8472/udp >/dev/null 2>&1 || true
            for p in ${INB_PORTS[@]+"${INB_PORTS[@]}"}; do
                if [[ "$p" -lt 8441 || "$p" -gt 8472 ]]; then
                    firewall-cmd --permanent --add-port="${p}/tcp" >/dev/null 2>&1 || true
                    firewall-cmd --permanent --add-port="${p}/udp" >/dev/null 2>&1 || true
                fi
            done
            for wp in ${WEB_PORTS[@]+"${WEB_PORTS[@]}"}; do
                firewall-cmd --permanent --add-port="${wp}/tcp" >/dev/null 2>&1 || true
            done
            firewall-cmd --reload >/dev/null 2>&1 || true
            ok "firewalld: Р С—Р С•РЎР‚РЎвЂљРЎвЂ№ ${PANEL_PORT}/tcp Р С‘ 8441-8472 (TCP/UDP) Р С•РЎвЂљР С”РЎР‚РЎвЂ№РЎвЂљРЎвЂ№"
            [[ ${#WEB_PORTS[@]} -gt 0 ]] && ok "firewalld: web-Р С—Р С•РЎР‚РЎвЂљРЎвЂ№ (${WEB_PORTS[*]})/tcp Р С•РЎвЂљР С”РЎР‚РЎвЂ№РЎвЂљРЎвЂ№"
        fi
    fi

    # 3) iptables / ip6tables
    if command -v iptables >/dev/null 2>&1; then
        iptables -C INPUT -p tcp --dport "${PANEL_PORT}" -j ACCEPT 2>/dev/null \
            || iptables -I INPUT -p tcp --dport "${PANEL_PORT}" -j ACCEPT 2>/dev/null || true
        iptables -C INPUT -p tcp --dport 8441:8472 -j ACCEPT 2>/dev/null \
            || iptables -I INPUT -p tcp --dport 8441:8472 -j ACCEPT 2>/dev/null || true
        iptables -C INPUT -p udp --dport 8441:8472 -j ACCEPT 2>/dev/null \
            || iptables -I INPUT -p udp --dport 8441:8472 -j ACCEPT 2>/dev/null || true
        for p in ${INB_PORTS[@]+"${INB_PORTS[@]}"}; do
            if [[ "$p" -lt 8441 || "$p" -gt 8472 ]]; then
                iptables -C INPUT -p tcp --dport "${p}" -j ACCEPT 2>/dev/null \
                    || iptables -I INPUT -p tcp --dport "${p}" -j ACCEPT 2>/dev/null || true
                iptables -C INPUT -p udp --dport "${p}" -j ACCEPT 2>/dev/null \
                    || iptables -I INPUT -p udp --dport "${p}" -j ACCEPT 2>/dev/null || true
            fi
        done
        for wp in ${WEB_PORTS[@]+"${WEB_PORTS[@]}"}; do
            iptables -C INPUT -p tcp --dport "${wp}" -j ACCEPT 2>/dev/null \
                || iptables -I INPUT -p tcp --dport "${wp}" -j ACCEPT 2>/dev/null || true
        done
        if command -v netfilter-persistent >/dev/null 2>&1; then
            netfilter-persistent save >/dev/null 2>&1 || true
        elif [[ -d /etc/iptables ]]; then
            iptables-save > /etc/iptables/rules.v4 2>/dev/null || true
        fi
        ok "iptables: Р С—РЎР‚Р В°Р Р†Р С‘Р В»Р В° РЎР‚Р В°Р В·РЎР‚Р ВµРЎв‚¬Р ВµР Р…Р С‘Р в„– Р Т‘Р В»РЎРЏ ${PANEL_PORT}/tcp Р С‘ 8441:8472 (TCP/UDP) Р Т‘Р С•Р В±Р В°Р Р†Р В»Р ВµР Р…РЎвЂ№"
    fi

    if command -v ip6tables >/dev/null 2>&1; then
        ip6tables -C INPUT -p tcp --dport "${PANEL_PORT}" -j ACCEPT 2>/dev/null \
            || ip6tables -I INPUT -p tcp --dport "${PANEL_PORT}" -j ACCEPT 2>/dev/null || true
        ip6tables -C INPUT -p tcp --dport 8441:8472 -j ACCEPT 2>/dev/null \
            || ip6tables -I INPUT -p tcp --dport 8441:8472 -j ACCEPT 2>/dev/null || true
        ip6tables -C INPUT -p udp --dport 8441:8472 -j ACCEPT 2>/dev/null \
            || ip6tables -I INPUT -p udp --dport 8441:8472 -j ACCEPT 2>/dev/null || true
        for wp in ${WEB_PORTS[@]+"${WEB_PORTS[@]}"}; do
            ip6tables -C INPUT -p tcp --dport "${wp}" -j ACCEPT 2>/dev/null \
                || ip6tables -I INPUT -p tcp --dport "${wp}" -j ACCEPT 2>/dev/null || true
        done
    fi
}

open_firewall_ports

# РІвЂќР‚РІвЂќР‚ 10. Р Р€РЎРѓРЎвЂљР В°Р Р…Р С•Р Р†Р С”Р В° CLI-РЎС“РЎвЂљР С‘Р В»Р С‘РЎвЂљРЎвЂ№ РЎС“Р С—РЎР‚Р В°Р Р†Р В»Р ВµР Р…Р С‘РЎРЏ `tachyon-panel` РІвЂќР‚РІвЂќР‚
cat > /usr/local/bin/tachyon-panel <<'EOFCLI'
#!/bin/bash
INSTALL_DIR="/opt/tachyon-ui"
BIN_PATH="$INSTALL_DIR/tachyon-ui"
DATA_DIR="/opt/tachyon-ui/data"
if [[ -f "$DATA_DIR/tachyon-ui.yaml" ]]; then
    CFG_FILE="$DATA_DIR/tachyon-ui.yaml"
elif [[ -f "$DATA_DIR/tachyon-ui.json" ]]; then
    CFG_FILE="$DATA_DIR/tachyon-ui.json"
else
    CFG_FILE="$DATA_DIR/tachyon-ui.yaml"
fi
SERVICE_NAME="tachyon-ui"

RED='\033[0;31m'; GREEN='\033[0;32m'; CYAN='\033[0;36m'; YELLOW='\033[1;33m'; NC='\033[0m'

get_setting_str() {
    local key="$1" def="${2:-}" val=""
    if [[ -f "$CFG_FILE" ]]; then
        if command -v python3 >/dev/null 2>&1; then
            val=$(python3 -c '
import json, re, sys
raw = open(sys.argv[1], encoding="utf-8", errors="ignore").read()
key, default = sys.argv[2], sys.argv[3]
if raw.lstrip().startswith("{"):
    try:
        d = json.loads(raw)
        v = d.get("settings", {}).get(key, default)
        print(default if v is None else v)
    except Exception:
        print(default)
else:
    parsed = None
    try:
        import yaml
        parsed = yaml.safe_load(raw)
    except Exception:
        parsed = None
    if isinstance(parsed, dict):
        v = ((parsed.get("panel") or {}).get("settings") or {}).get(key, parsed.get("settings", {}).get(key, default))
        print(default if v is None else v)
    else:
        m = re.search(r"(?m)^\s*" + re.escape(key) + r":\s*(.+?)\s*$", raw)
        if m:
            v = m.group(1).strip().strip("\"\x27")
            print(default if v in ("null", "~") else v)
        else:
            print(default)
' "$CFG_FILE" "$key" "$def" 2>/dev/null || true)
        elif command -v jq >/dev/null 2>&1 && head -c 64 "$CFG_FILE" | grep -q '{'; then
            val=$(jq -r --arg k "$key" --arg d "$def" '.settings[$k] // $d' "$CFG_FILE" 2>/dev/null || true)
        else
            val=$(grep -E -o "(\"${key}\": *\"[^\"]*\"|^[[:space:]]*${key}: *[^\n#]+)" "$CFG_FILE" 2>/dev/null | head -1 | sed -E 's/^[^:]+:[[:space:]]*"?([^"#]*)"?[[:space:]]*$/\1/' || true)
            [[ -z "$val" ]] && val="$def"
        fi
    else
        val="$def"
    fi
    echo "$val"
}

get_setting_num() {
    local key="$1" def="${2:-0}" val=""
    if [[ -f "$CFG_FILE" ]]; then
        if command -v python3 >/dev/null 2>&1; then
            val=$(python3 -c '
import json, re, sys
raw = open(sys.argv[1], encoding="utf-8", errors="ignore").read()
key, default = sys.argv[2], sys.argv[3]
if raw.lstrip().startswith("{"):
    try:
        d = json.loads(raw)
        v = d.get("settings", {}).get(key, default)
        print(default if v is None or v == "" else v)
    except Exception:
        print(default)
else:
    parsed = None
    try:
        import yaml
        parsed = yaml.safe_load(raw)
    except Exception:
        parsed = None
    if isinstance(parsed, dict):
        v = ((parsed.get("panel") or {}).get("settings") or {}).get(key, parsed.get("settings", {}).get(key, default))
        print(default if v is None or v == "" else v)
    else:
        m = re.search(r"(?m)^\s*" + re.escape(key) + r":\s*([0-9]+)\s*$", raw)
        print(m.group(1) if m else default)
' "$CFG_FILE" "$key" "$def" 2>/dev/null || true)
        elif command -v jq >/dev/null 2>&1 && head -c 64 "$CFG_FILE" | grep -q '{'; then
            val=$(jq -r --arg k "$key" --arg d "$def" '.settings[$k] // $d' "$CFG_FILE" 2>/dev/null || true)
        else
            val=$(grep -E -o "(\"${key}\": *|^[[:space:]]*${key}: *)[0-9]+" "$CFG_FILE" 2>/dev/null | head -1 | awk -F: '{gsub(/ /,"",$2); print $2}' || true)
        fi
    fi
    [[ -z "$val" ]] && val="$def"
    echo "$val"
}

get_port() {
    get_setting_num "listen_port" "2053"
}

get_host() {
    local h
    h=$(get_setting_str "public_host" "")
    [[ -z "$h" ]] && h=$(curl -4 -fsSL --max-time 3 https://api.ipify.org 2>/dev/null \
        || curl -6 -fsSL --max-time 3 https://api64.ipify.org 2>/dev/null \
        || hostname -I 2>/dev/null | awk '{print $1}' \
        || echo "127.0.0.1")
    echo "$h"
}

format_base_url_path() {
    local raw="$1"
    raw="${raw#/}"
    raw="${raw%/}"
    if [[ -z "$raw" ]]; then
        echo ""
    else
        echo "/${raw}"
    fi
}

build_panel_url() {
    local host="$1" port="$2" tls_mode="$3" https_port="$4" base_path="$5"
    local url_path scheme display_host="$host"
    if [[ "$display_host" == *:* && "$display_host" != \[* ]]; then
        display_host="[${display_host}]"
    fi
    url_path=$(format_base_url_path "$base_path")
    if [[ "$tls_mode" == "https" ]]; then
        scheme="https"
    else
        scheme="http"
    fi
    if [[ "$https_port" -gt 0 ]]; then
        if [[ "$https_port" -eq 443 ]]; then
            echo "https://${display_host}${url_path}"
        else
            echo "https://${display_host}:${https_port}${url_path}"
        fi
    else
        echo "${scheme}://${display_host}:${port}${url_path}"
    fi
}

open_fw_tcp_port() {
    local p="$1"
    [[ -z "$p" || "$p" -le 0 ]] && return 0
    if command -v ufw >/dev/null 2>&1 && ufw status 2>/dev/null | grep -qi "Status: active"; then
        ufw allow "${p}/tcp" >/dev/null 2>&1 || true
    fi
    if command -v firewall-cmd >/dev/null 2>&1 && firewall-cmd --state >/dev/null 2>&1; then
        firewall-cmd --permanent --add-port="${p}/tcp" >/dev/null 2>&1 || true
        firewall-cmd --reload >/dev/null 2>&1 || true
    fi
    if command -v iptables >/dev/null 2>&1; then
        iptables -C INPUT -p tcp --dport "${p}" -j ACCEPT 2>/dev/null \
            || iptables -I INPUT -p tcp --dport "${p}" -j ACCEPT 2>/dev/null || true
    fi
    if command -v ip6tables >/dev/null 2>&1; then
        ip6tables -C INPUT -p tcp --dport "${p}" -j ACCEPT 2>/dev/null \
            || ip6tables -I INPUT -p tcp --dport "${p}" -j ACCEPT 2>/dev/null || true
    fi
}

open_web_ports() {
    local p_http="${1:-80}" p_https="${2:-443}"
    open_fw_tcp_port "$p_http"
    open_fw_tcp_port "$p_https"
    if command -v netfilter-persistent >/dev/null 2>&1; then
        netfilter-persistent save >/dev/null 2>&1 || true
    elif [[ -d /etc/iptables ]]; then
        iptables-save > /etc/iptables/rules.v4 2>/dev/null || true
    fi
    echo -e "${GREEN}[+] Web-Р С—Р С•РЎР‚РЎвЂљРЎвЂ№ ${p_http}/tcp Р С‘ ${p_https}/tcp Р С—РЎР‚Р С•Р Р†Р ВµРЎР‚Р ВµР Р…РЎвЂ№/Р С•РЎвЂљР С”РЎР‚РЎвЂ№РЎвЂљРЎвЂ№ Р Р† Р СР ВµР В¶РЎРѓР ВµРЎвЂљР ВµР Р†Р С•Р С РЎРЊР С”РЎР‚Р В°Р Р…Р Вµ.${NC}"
}

show_info() {
    local port host user tls_mode http_port https_port domain base_path site_mode
    local display_host panel_url sub_url base_lbl
    port=$(get_port)
    host=$(get_host)
    user=$(get_setting_str "admin_user" "admin")
    tls_mode=$(get_setting_str "web_tls_mode" "auto")
    http_port=$(get_setting_num "web_http_port" "0")
    https_port=$(get_setting_num "web_https_port" "0")
    domain=$(get_setting_str "web_domain" "")
    base_path=$(get_setting_str "web_base_path" "")
    site_mode=$(get_setting_str "site_mode" "")

    display_host="${domain:-$host}"
    panel_url=$(build_panel_url "$display_host" "$port" "$tls_mode" "$https_port" "$base_path")
    sub_url=$(build_panel_url "$display_host" "$port" "$tls_mode" "$https_port" "/sub/tachyon-all")
    base_lbl="${base_path:-"(Р С”Р С•РЎР‚Р ВµР Р…РЎРЉ /)"}"

    echo ""
    echo -e "${CYAN}РІвЂќР‚РІвЂќР‚РІвЂќР‚ Tachyon-UI & Core РІР‚вЂќ Р ВР Р…РЎвЂћР С•РЎР‚Р СР В°РЎвЂ Р С‘РЎРЏ РІвЂќР‚РІвЂќР‚РІвЂќР‚${NC}"
    echo -e "  Р РЋРЎвЂљР В°РЎвЂљРЎС“РЎРѓ РЎРѓР В»РЎС“Р В¶Р В±РЎвЂ№:     $(systemctl is-active $SERVICE_NAME 2>/dev/null)"
    echo -e "  Р СџР В°Р Р…Р ВµР В»РЎРЉ РЎС“Р С—РЎР‚Р В°Р Р†Р В»Р ВµР Р…Р С‘РЎРЏ: ${GREEN}${panel_url}${NC}"
    if [[ "$tls_mode" == "auto" && "$https_port" -eq 0 ]]; then
        echo -e "  HTTPS (auto TLS):  ${GREEN}https://${display_host}:${port}$(format_base_url_path "$base_path")${NC}"
    fi
    echo -e "  Р С™Р В»Р С‘Р ВµР Р…РЎвЂљРЎРѓР С”Р С‘Р в„– Р С—Р С•РЎР‚РЎвЂљР В°Р В»: ${GREEN}${sub_url}${NC}"
    echo -e "  Р вЂєР С•Р С–Р С‘Р Р… Р В°Р Т‘Р СР С‘Р Р…Р В°:      ${CYAN}${user}${NC}"
    echo -e "  web_tls_mode:      ${CYAN}${tls_mode}${NC}"
    echo -e "  listen_port:       ${CYAN}${port}${NC}"
    echo -e "  web_http_port:     ${CYAN}${http_port}${NC}"
    echo -e "  web_https_port:    ${CYAN}${https_port}${NC}"
    echo -e "  web_domain:        ${CYAN}${domain:-"(Р Р…Р Вµ Р В·Р В°Р Т‘Р В°Р Р…)"}${NC}"
    echo -e "  web_base_path:     ${CYAN}${base_lbl}${NC}"
    echo -e "  site_mode:         ${CYAN}${site_mode:-"(Р С—Р С• РЎС“Р СР С•Р В»РЎвЂЎР В°Р Р…Р С‘РЎР‹)"}${NC}"
    echo -e "  Р С™Р С•Р Р…РЎвЂћР С‘Р С–РЎС“РЎР‚Р В°РЎвЂ Р С‘РЎРЏ:      ${CFG_FILE}"
    echo ""
}

reset_creds() {
    read -rp "Р СњР С•Р Р†РЎвЂ№Р в„– Р В»Р С•Р С–Р С‘Р Р… Р В°Р Т‘Р СР С‘Р Р…Р С‘РЎРѓРЎвЂљРЎР‚Р В°РЎвЂљР С•РЎР‚Р В° [admin]: " new_user
    new_user="${new_user:-admin}"
    read -rp "Р СњР С•Р Р†РЎвЂ№Р в„– Р С—Р В°РЎР‚Р С•Р В»РЎРЉ Р В°Р Т‘Р СР С‘Р Р…Р С‘РЎРѓРЎвЂљРЎР‚Р В°РЎвЂљР С•РЎР‚Р В°: " new_pass
    if [[ -z "$new_pass" ]]; then
        echo -e "${RED}Р СџР В°РЎР‚Р С•Р В»РЎРЉ Р Р…Р Вµ Р СР С•Р В¶Р ВµРЎвЂљ Р В±РЎвЂ№РЎвЂљРЎРЉ Р С—РЎС“РЎРѓРЎвЂљРЎвЂ№Р С.${NC}"
        return 1
    fi
    systemctl stop "$SERVICE_NAME" 2>/dev/null || true
    if TACHYON_ADMIN_USER="$new_user" TACHYON_ADMIN_PASS="$new_pass" \
        "$INSTALL_DIR/tachyon-ui" --reset-creds "$DATA_DIR"; then
        systemctl start "$SERVICE_NAME"
        echo -e "${GREEN}[+] Р Р€РЎвЂЎРЎвЂРЎвЂљР Р…РЎвЂ№Р Вµ Р Т‘Р В°Р Р…Р Р…РЎвЂ№Р Вµ Р С•Р В±Р Р…Р С•Р Р†Р В»Р ВµР Р…РЎвЂ№: Р В»Р С•Р С–Р С‘Р Р…=${new_user}${NC}"
    else
        systemctl start "$SERVICE_NAME" 2>/dev/null || true
        echo -e "${RED}[x] Р СњР Вµ РЎС“Р Т‘Р В°Р В»Р С•РЎРѓРЎРЉ Р С•Р В±Р Р…Р С•Р Р†Р С‘РЎвЂљРЎРЉ РЎС“РЎвЂЎРЎвЂРЎвЂљР Р…РЎвЂ№Р Вµ Р Т‘Р В°Р Р…Р Р…РЎвЂ№Р Вµ.${NC}"
        return 1
    fi
}

reset_web_path() {
    if [[ ! -f "$CFG_FILE" ]]; then
        echo -e "${RED}[x] Р В¤Р В°Р в„–Р В» Р С”Р С•Р Р…РЎвЂћР С‘Р С–РЎС“РЎР‚Р В°РЎвЂ Р С‘Р С‘ Р Р…Р Вµ Р Р…Р В°Р в„–Р Т‘Р ВµР Р…: ${CFG_FILE}${NC}"
        return 1
    fi
    local backup_file
    backup_file="${CFG_FILE}.bak.$(date +%Y%m%d_%H%M%S)"
    cp -f "$CFG_FILE" "$backup_file" || {
        echo -e "${RED}[x] Р СњР Вµ РЎС“Р Т‘Р В°Р В»Р С•РЎРѓРЎРЉ РЎРѓР С•Р В·Р Т‘Р В°РЎвЂљРЎРЉ Р В±РЎРЊР С”Р В°Р С— ${backup_file}${NC}"
        return 1
    }
    echo -e "${CYAN}[*] Р РЋР С•Р В·Р Т‘Р В°Р Р… Р В±РЎРЊР С”Р В°Р С— Р С”Р С•Р Р…РЎвЂћР С‘Р С–РЎС“РЎР‚Р В°РЎвЂ Р С‘Р С‘: ${backup_file}${NC}"

    systemctl stop "$SERVICE_NAME" 2>/dev/null || true

    local updated=0
    if [[ "$CFG_FILE" == *.yaml ]]; then
        if command -v python3 >/dev/null 2>&1; then
            if python3 -c '
import re, sys
path = sys.argv[1]
lines = open(path, "r", encoding="utf-8").read().splitlines(keepends=True)
out, in_panel, in_settings = [], False, False
seen = {"web_base_path": False, "web_domain_only": False, "web_tls_mode": False}
for ln in lines:
    s = ln.rstrip("\r\n")
    if re.match(r"^panel:\s*$", s):
        in_panel, in_settings = True, False
    elif in_panel and re.match(r"^[^\s#]", s):
        in_panel, in_settings = False, False
    elif in_panel and re.match(r"^  settings:\s*$", s):
        in_settings = True
    elif in_settings and re.match(r"^  [^\s#]", s):
        if not seen["web_domain_only"]:
            out.append("    web_domain_only: false\n")
            seen["web_domain_only"] = True
        in_settings = False
    if in_settings:
        if re.match(r"^    web_base_path:", s):
            ln = "    web_base_path: \"\"\n"; seen["web_base_path"] = True
        elif re.match(r"^    web_domain_only:", s):
            ln = "    web_domain_only: false\n"; seen["web_domain_only"] = True
        elif re.match(r"^    web_tls_mode:", s):
            ln = "    web_tls_mode: auto\n"; seen["web_tls_mode"] = True
    out.append(ln)
with open(path + ".tmp", "w", encoding="utf-8") as f:
    f.writelines(out)
' "$CFG_FILE"; then
                mv -f "${CFG_FILE}.tmp" "$CFG_FILE"
                updated=1
            else
                rm -f "${CFG_FILE}.tmp"
            fi
        else
            sed -i -E 's/^(    web_base_path:).*/\1 ""/; s/^(    web_domain_only:).*/\1 false/; s/^(    web_tls_mode:).*/\1 auto/' "$CFG_FILE"
            updated=1
        fi
    elif command -v python3 >/dev/null 2>&1; then
        if python3 -c '
import json, sys
path = sys.argv[1]
with open(path, "r", encoding="utf-8") as f:
    data = json.load(f)
if not isinstance(data.get("settings"), dict):
    data["settings"] = {}
data["settings"]["web_base_path"] = ""
data["settings"]["web_domain_only"] = False
data["settings"]["web_tls_mode"] = "auto"
tmp = path + ".tmp"
with open(tmp, "w", encoding="utf-8") as f:
    json.dump(data, f, ensure_ascii=False, indent=2)
    f.write("\n")
' "$CFG_FILE"; then
            mv -f "${CFG_FILE}.tmp" "$CFG_FILE"
            updated=1
        else
            rm -f "${CFG_FILE}.tmp"
        fi
    elif command -v jq >/dev/null 2>&1; then
        if jq '.settings.web_base_path = "" | .settings.web_domain_only = false | .settings.web_tls_mode = "auto"' "$CFG_FILE" > "${CFG_FILE}.tmp"; then
            mv -f "${CFG_FILE}.tmp" "$CFG_FILE"
            updated=1
        else
            rm -f "${CFG_FILE}.tmp"
        fi
    else
        sed -i -E 's/("web_base_path": *)"[^"]*"/\1""/; s/("web_domain_only": *)(true|false)/\1false/; s/("web_tls_mode": *)"[^"]*"/\1"auto"/' "$CFG_FILE"
        updated=1
    fi

    if [[ "$updated" -ne 1 ]]; then
        echo -e "${RED}[x] Р С›РЎв‚¬Р С‘Р В±Р С”Р В° Р С•Р В±Р Р…Р С•Р Р†Р В»Р ВµР Р…Р С‘РЎРЏ web_base_path Р Р† ${CFG_FILE}${NC}"
        systemctl start "$SERVICE_NAME" 2>/dev/null || true
        return 1
    fi

    systemctl restart "$SERVICE_NAME"
    local port host tls_mode https_port domain display_host access_url
    port=$(get_port)
    host=$(get_host)
    tls_mode=$(get_setting_str "web_tls_mode" "auto")
    https_port=$(get_setting_num "web_https_port" "0")
    domain=$(get_setting_str "web_domain" "")
    display_host="${domain:-$host}"
    access_url=$(build_panel_url "$display_host" "$port" "$tls_mode" "$https_port" "")
    echo -e "${GREEN}[+] settings.web_base_path, web_domain_only Р С‘ web_tls_mode РЎРѓР В±РЎР‚Р С•РЎв‚¬Р ВµР Р…РЎвЂ№, РЎРѓР В»РЎС“Р В¶Р В±Р В° Р С—Р ВµРЎР‚Р ВµР В·Р В°Р С—РЎС“РЎвЂ°Р ВµР Р…Р В°.${NC}"
    echo -e "  Р С’Р Т‘РЎР‚Р ВµРЎРѓ Р Т‘Р С•РЎРѓРЎвЂљРЎС“Р С—Р В°: ${GREEN}${access_url}${NC}"
}

change_port() {
    read -rp "Р СњР С•Р Р†РЎвЂ№Р в„– Р С—Р С•РЎР‚РЎвЂљ Р С—Р В°Р Р…Р ВµР В»Р С‘ [2053]: " new_port
    new_port="${new_port:-2053}"
    systemctl stop "$SERVICE_NAME" 2>/dev/null || true
    if [[ -f "$CFG_FILE" ]]; then
        sed -i -E "s/\"listen_port\": *[0-9]+/\"listen_port\": ${new_port}/" "$CFG_FILE"
    fi
    open_fw_tcp_port "${new_port}"
    systemctl start "$SERVICE_NAME"
    echo -e "${GREEN}[+] Р СџР С•РЎР‚РЎвЂљ Р С—Р В°Р Р…Р ВµР В»Р С‘ Р С‘Р В·Р СР ВµР Р…РЎвЂР Р… Р Р…Р В° ${new_port} Р С‘ Р С•РЎвЂљР С”РЎР‚РЎвЂ№РЎвЂљ Р Р† РЎвЂћР В°Р ВµРЎР‚Р Р†Р С•Р В»Р Вµ.${NC}"
}

update_panel() {
    echo -e "${CYAN}[*] Р С›Р В±Р Р…Р С•Р Р†Р В»Р ВµР Р…Р С‘Р Вµ Tachyon-UI Р Т‘Р С• Р С—Р С•РЎРѓР В»Р ВµР Т‘Р Р…Р ВµР С–Р С• РЎР‚Р ВµР В»Р С‘Р В·Р В° Р Р…Р В° GitHub...${NC}"
    local ui_arch url tmpdir bin_found
    case "$(uname -m)" in
        aarch64|arm64) ui_arch="arm64" ;;
        *)             ui_arch="amd64" ;;
    esac
    url="https://github.com/Dushnilin/tachyon-ui/releases/latest/download/tachyon-ui-linux-${ui_arch}.tar.gz"
    echo -e "${CYAN}[*] Р РЋР С”Р В°РЎвЂЎР С‘Р Р†Р В°Р Р…Р С‘Р Вµ ${url}...${NC}"
    tmpdir=$(mktemp -d)
    if curl -fsSL "$url" -o "$tmpdir/ui.tar.gz" && { tar --no-same-owner --no-same-permissions -xzf "$tmpdir/ui.tar.gz" -C "$tmpdir" 2>/dev/null || tar -oxzf "$tmpdir/ui.tar.gz" -C "$tmpdir"; }; then
        bin_found=$(find "$tmpdir" -type f -name "tachyon-ui" | head -1)
        if [[ -n "$bin_found" ]]; then
            systemctl stop "$SERVICE_NAME" 2>/dev/null || true
            cp -f "$bin_found" "$BIN_PATH"
            chmod 0755 "$BIN_PATH"
            systemctl start "$SERVICE_NAME"
            echo -e "${GREEN}[+] Р СџР В°Р Р…Р ВµР В»РЎРЉ Tachyon-UI РЎС“РЎРѓР С—Р ВµРЎв‚¬Р Р…Р С• Р С•Р В±Р Р…Р С•Р Р†Р В»Р ВµР Р…Р В° Р С‘ Р С—Р ВµРЎР‚Р ВµР В·Р В°Р С—РЎС“РЎвЂ°Р ВµР Р…Р В°!${NC}"
        else
            echo -e "${RED}[x] Р вЂР С‘Р Р…Р В°РЎР‚Р Р…РЎвЂ№Р в„– РЎвЂћР В°Р в„–Р В» tachyon-ui Р Р…Р Вµ Р Р…Р В°Р в„–Р Т‘Р ВµР Р… Р Р† Р В°РЎР‚РЎвЂ¦Р С‘Р Р†Р Вµ${NC}"
        fi
    else
        echo -e "${RED}[x] Р С›РЎв‚¬Р С‘Р В±Р С”Р В° РЎРѓР С”Р В°РЎвЂЎР С‘Р Р†Р В°Р Р…Р С‘РЎРЏ ${url}${NC}"
    fi
    rm -rf "$tmpdir"
}

update_core() {
    echo -e "${CYAN}[*] Р СџР С•Р С‘РЎРѓР С” Р С—Р С•РЎРѓР В»Р ВµР Т‘Р Р…Р ВµР С–Р С• РЎР‚Р ВµР В»Р С‘Р В·Р В° Dushnilin/tachyon-core Р Р…Р В° GitHub...${NC}"
    local tag arch_part alt_arch="" url tmpdir
    tag=$(curl -fsSLI --max-time 8 -o /dev/null -w '%{url_effective}' "https://github.com/Dushnilin/tachyon-core/releases/latest" | awk -F/ '{print $NF}')
    [[ -z "$tag" || "$tag" == "latest" ]] && tag="v0.4.0"
    case "$(uname -m)" in
        aarch64|arm64) arch_part="aarch64" ;;
        armv7*)        arch_part="armv7" ;;
        riscv64)       arch_part="riscv64" ;;
        *)             arch_part="x86_64"; alt_arch="linux-amd64" ;;
    esac
    url="https://github.com/Dushnilin/tachyon-core/releases/download/${tag}/tachyon-core-${arch_part}-${tag}.tar.gz"
    echo -e "${CYAN}[*] Р РЋР С”Р В°РЎвЂЎР С‘Р Р†Р В°Р Р…Р С‘Р Вµ ${url}...${NC}"
    tmpdir=$(mktemp -d)
    if ! curl -fsSL "$url" -o "$tmpdir/core.tar.gz" && [[ -n "$alt_arch" ]]; then
        url="https://github.com/Dushnilin/tachyon-core/releases/download/${tag}/tachyon-core-${alt_arch}-${tag}.tar.gz"
        echo -e "${CYAN}[*] Р СџРЎР‚Р С•Р В±РЎС“Р ВµР С Р В·Р В°Р С—Р В°РЎРѓР Р…Р С•Р в„– Р В°РЎР‚РЎвЂ¦Р С‘Р Р† ${url}...${NC}"
        curl -fsSL "$url" -o "$tmpdir/core.tar.gz" || true
    fi
    if [[ -s "$tmpdir/core.tar.gz" ]] && { tar --no-same-owner --no-same-permissions -xzf "$tmpdir/core.tar.gz" -C "$tmpdir" 2>/dev/null || tar -oxzf "$tmpdir/core.tar.gz" -C "$tmpdir"; }; then
        local bin_found
        bin_found=$(find "$tmpdir" -type f -name "tachyon-core*" ! -name "*.tar.gz" | head -1)
        if [[ -n "$bin_found" ]]; then
            systemctl stop "$SERVICE_NAME" 2>/dev/null || true
            mkdir -p "$DATA_DIR/bin"
            cp -f "$bin_found" "$DATA_DIR/bin/tachyon-core"
            chmod 0755 "$DATA_DIR/bin/tachyon-core"
            systemctl start "$SERVICE_NAME"
            echo -e "${GREEN}[+] Р вЂќР Р†Р С‘Р В¶Р С•Р С” tachyon-core РЎС“РЎРѓР С—Р ВµРЎв‚¬Р Р…Р С• Р С•Р В±Р Р…Р С•Р Р†Р В»РЎвЂР Р… Р Т‘Р С• ${tag} Р С‘ Р С—Р ВµРЎР‚Р ВµР В·Р В°Р С—РЎС“РЎвЂ°Р ВµР Р…!${NC}"
        fi
    else
        echo -e "${RED}[x] Р С›РЎв‚¬Р С‘Р В±Р С”Р В° РЎРѓР С”Р В°РЎвЂЎР С‘Р Р†Р В°Р Р…Р С‘РЎРЏ РЎР‚Р ВµР В»Р С‘Р В·Р В° ${tag}${NC}"
    fi
    rm -rf "$tmpdir"
}

case "${1:-}" in
    status)         systemctl status "$SERVICE_NAME" --no-pager ;;
    start)          systemctl start "$SERVICE_NAME" && echo -e "${GREEN}[+] Р вЂ”Р В°Р С—РЎС“РЎвЂ°Р ВµР Р…Р С•${NC}" ;;
    stop)           systemctl stop "$SERVICE_NAME" && echo -e "${YELLOW}[!] Р С›РЎРѓРЎвЂљР В°Р Р…Р С•Р Р†Р В»Р ВµР Р…Р С•${NC}" ;;
    restart)        systemctl restart "$SERVICE_NAME" && echo -e "${GREEN}[+] Р СџР ВµРЎР‚Р ВµР В·Р В°Р С—РЎС“РЎвЂ°Р ВµР Р…Р С•${NC}" ;;
    logs)           journalctl -u "$SERVICE_NAME" -f -n 100 ;;
    info)           show_info ;;
    reset-pass)     reset_creds ;;
    reset-path)     reset_web_path ;;
    set-port)       change_port ;;
    open-web-ports) open_web_ports "${2:-80}" "${3:-443}" ;;
    update-panel)   update_panel ;;
    update-core)    update_core ;;
    ctl)            shift; "$INSTALL_DIR/tachyon-ui" ctl "$@" -d "$DATA_DIR" ;;
    url)            "$INSTALL_DIR/tachyon-ui" ctl url -d "$DATA_DIR" ;;
    operators)      "$INSTALL_DIR/tachyon-ui" ctl operators -d "$DATA_DIR" ;;
    menu)           "$INSTALL_DIR/tachyon-ui" ctl menu -d "$DATA_DIR" ;;
    *)
        echo ""
        echo -e "${CYAN}РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’${NC}"
        echo -e "  ${GREEN}Tachyon-UI CLI${NC} РІР‚вЂќ Р Р€Р С—РЎР‚Р В°Р Р†Р В»Р ВµР Р…Р С‘Р Вµ Р С—Р В°Р Р…Р ВµР В»РЎРЉРЎР‹ Р С‘ РЎРЏР Т‘РЎР‚Р С•Р С"
        echo -e "${CYAN}РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’${NC}"
        echo "  1) Р СџР С•Р С”Р В°Р В·Р В°РЎвЂљРЎРЉ РЎРѓРЎРѓРЎвЂ№Р В»Р С”Р С‘ Р С‘ РЎРѓРЎвЂљР В°РЎвЂљРЎС“РЎРѓ (info)"
        echo "  2) Р СџР ВµРЎР‚Р ВµР В·Р В°Р С—РЎС“РЎРѓРЎвЂљР С‘РЎвЂљРЎРЉ Р С—Р В°Р Р…Р ВµР В»РЎРЉ Р С‘ РЎРЏР Т‘РЎР‚Р С• (restart)"
        echo "  3) Р СџРЎР‚Р С•РЎРѓР СР С•РЎвЂљРЎР‚ Р В»Р С•Р С–Р С•Р Р† Р Р† РЎР‚Р ВµР В°Р В»РЎРЉР Р…Р С•Р С Р Р†РЎР‚Р ВµР СР ВµР Р…Р С‘ (logs)"
        echo "  4) Р РЋР В±РЎР‚Р С•РЎРѓР С‘РЎвЂљРЎРЉ Р В»Р С•Р С–Р С‘Р Р… Р С‘ Р С—Р В°РЎР‚Р С•Р В»РЎРЉ Р В°Р Т‘Р СР С‘Р Р…Р С‘РЎРѓРЎвЂљРЎР‚Р В°РЎвЂљР С•РЎР‚Р В° (reset-pass)"
        echo "  5) Р РЋР В±РЎР‚Р С•РЎРѓР С‘РЎвЂљРЎРЉ РЎРѓР С”РЎР‚РЎвЂ№РЎвЂљРЎвЂ№Р в„– Р С—РЎС“РЎвЂљРЎРЉ Р С—Р В°Р Р…Р ВµР В»Р С‘ web_base_path (reset-path)"
        echo "  6) Р ВР В·Р СР ВµР Р…Р С‘РЎвЂљРЎРЉ Р С—Р С•РЎР‚РЎвЂљ Р С—Р В°Р Р…Р ВµР В»Р С‘ (set-port)"
        echo "  7) Р С›РЎвЂљР С”РЎР‚РЎвЂ№РЎвЂљРЎРЉ Р С—Р С•РЎР‚РЎвЂљРЎвЂ№ 80/tcp Р С‘ 443/tcp Р Р† РЎвЂћР В°Р ВµРЎР‚Р Р†Р С•Р В»Р Вµ (open-web-ports)"
        echo "  8) Р С›Р В±Р Р…Р С•Р Р†Р С‘РЎвЂљРЎРЉ Р Т‘Р Р†Р С‘Р В¶Р С•Р С” tachyon-core РЎРѓ GitHub (update-core)"
        echo "  9) Р С›Р В±Р Р…Р С•Р Р†Р С‘РЎвЂљРЎРЉ Р С—Р В°Р Р…Р ВµР В»РЎРЉ tachyon-ui РЎРѓ GitHub (update-panel)"
        echo " 10) Р С›РЎРѓРЎвЂљР В°Р Р…Р С•Р Р†Р С‘РЎвЂљРЎРЉ РЎРѓР В»РЎС“Р В¶Р В±РЎС“ (stop)"
        echo " 11) Р В Р В°РЎРѓРЎв‚¬Р С‘РЎР‚Р ВµР Р…Р Р…Р С•Р Вµ Р СР ВµР Р…РЎР‹ РЎС“Р С—РЎР‚Р В°Р Р†Р В»Р ВµР Р…Р С‘РЎРЏ (ctl menu)"
        echo "  0) Р вЂ™РЎвЂ№РЎвЂ¦Р С•Р Т‘"
        echo ""
        read -rp "Р вЂ™РЎвЂ№Р В±Р ВµРЎР‚Р С‘РЎвЂљР Вµ Р Т‘Р ВµР в„–РЎРѓРЎвЂљР Р†Р С‘Р Вµ [0-11]: " choice
        case "$choice" in
            1) show_info ;;
            2) systemctl restart "$SERVICE_NAME" && show_info ;;
            3) journalctl -u "$SERVICE_NAME" -f -n 100 ;;
            4) reset_creds ;;
            5) reset_web_path ;;
            6) change_port ;;
            7) open_web_ports 80 443 ;;
            8) update_core ;;
            9) update_panel ;;
            10) systemctl stop "$SERVICE_NAME" ;;
            11) "$INSTALL_DIR/tachyon-ui" ctl menu -d "$DATA_DIR" ;;
            *) exit 0 ;;
        esac
        ;;
esac
EOFCLI
chmod +x /usr/local/bin/tachyon-panel
ln -sf /usr/local/bin/tachyon-panel /usr/local/bin/tachyon-ui-cli 2>/dev/null || true

# РІвЂќР‚РІвЂќР‚ 11. Р ВРЎвЂљР С•Р С–Р С•Р Р†РЎвЂ№Р в„– Р С•РЎвЂљРЎвЂЎРЎвЂРЎвЂљ РІвЂќР‚РІвЂќР‚
echo ""
echo "РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’"
ok "Tachyon-UI + Tachyon Core РЎС“РЎРѓР С—Р ВµРЎв‚¬Р Р…Р С• РЎС“РЎРѓРЎвЂљР В°Р Р…Р С•Р Р†Р В»Р ВµР Р…РЎвЂ№ Р С‘ Р В·Р В°Р С—РЎС“РЎвЂ°Р ВµР Р…РЎвЂ№!"
echo "РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’"
echo ""
echo -e "  Р СџР В°Р Р…Р ВµР В»РЎРЉ РЎС“Р С—РЎР‚Р В°Р Р†Р В»Р ВµР Р…Р С‘РЎРЏ:     ${CYAN}http://${DISPLAY_HOST}:${PANEL_PORT}${NC}"
echo -e "  Р РЋРЎвЂљРЎР‚Р В°Р Р…Р С‘РЎвЂ Р В° Р С—Р С•Р Т‘Р С—Р С‘РЎРѓР С”Р С‘:     ${CYAN}http://${DISPLAY_HOST}:${PANEL_PORT}/sub/tachyon-all${NC}"
echo -e "  Р вЂєР С•Р С–Р С‘Р Р…:                 ${CYAN}admin${NC}"
if [[ "$IS_FRESH_INSTALL" -eq 1 ]]; then
echo -e "  Р СџР В°РЎР‚Р С•Р В»РЎРЉ:                ${GREEN}${ADMIN_PASS}${NC}"
else
echo -e "  Р СџР В°РЎР‚Р С•Р В»РЎРЉ:                ${YELLOW}(РЎРѓР С•РЎвЂ¦РЎР‚Р В°Р Р…РЎвЂР Р… РЎРѓРЎС“РЎвЂ°Р ВµРЎРѓРЎвЂљР Р†РЎС“РЎР‹РЎвЂ°Р С‘Р в„– Р С‘Р В· $DATA_DIR/tachyon-ui.yaml)${NC}"
fi
echo ""
echo -e "  Р С›РЎвЂљР С”РЎР‚РЎвЂ№РЎвЂљРЎвЂ№Р Вµ Р С—Р С•РЎР‚РЎвЂљРЎвЂ№:        ${GREEN}${PANEL_PORT}/tcp (Р С—Р В°Р Р…Р ВµР В»РЎРЉ), 8441-8472/tcp+udp (32 Р С—РЎР‚Р С•РЎвЂљР С•Р С”Р С•Р В»Р В°)${NC}"
echo -e "  CLI-Р СР ВµР Р…РЎР‹ РЎС“Р С—РЎР‚Р В°Р Р†Р В»Р ВµР Р…Р С‘РЎРЏ:   ${GREEN}tachyon-panel${NC} (Р С‘Р В»Р С‘ tachyon-panel {info|restart|logs|reset-pass|reset-path|set-port|open-web-ports})"
echo -e "  Р С™Р В°РЎвЂљР В°Р В»Р С•Р С– РЎС“РЎРѓРЎвЂљР В°Р Р…Р С•Р Р†Р С”Р С‘:     ${INSTALL_DIR}"
echo -e "  Р С™Р В°РЎвЂљР В°Р В»Р С•Р С– Р Т‘Р В°Р Р…Р Р…РЎвЂ№РЎвЂ¦:        ${DATA_DIR}"
echo -e "  Р вЂР С‘Р Р…Р В°РЎР‚Р Р…РЎвЂ№Р в„– РЎвЂћР В°Р в„–Р В» РЎРЏР Т‘РЎР‚Р В°:    ${CORE_BIN_PATH}"
echo -e "  Р Р€Р С—РЎР‚Р В°Р Р†Р В»Р ВµР Р…Р С‘Р Вµ РЎРѓР В»РЎС“Р В¶Р В±Р С•Р в„–:    systemctl {status|restart|stop} ${SERVICE_NAME}"
echo ""
echo "РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’РІвЂўС’"
