#!/bin/bash
# в”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђ
# Tachyon-UI + Tachyon Core вЂ” РђРІС‚РѕРјР°С‚РёС‡РµСЃРєРёР№ СѓСЃС‚Р°РЅРѕРІС‰РёРє РґР»СЏ Linux
# РџРѕРґРґРµСЂР¶РёРІР°РµС‚: Ubuntu, Debian, AlmaLinux, Rocky, CentOS, Fedora, Arch
# в”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђв”Ђ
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
            echo "РСЃРїРѕР»СЊР·РѕРІР°РЅРёРµ: sudo bash install.sh [--grant]" >&2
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

# Р¦РІРµС‚Р°
RED='\033[0;31m'; GREEN='\033[0;32m'; CYAN='\033[0;36m'; YELLOW='\033[1;33m'; NC='\033[0m'
info()  { echo -e "${CYAN}[*]${NC} $*"; }
ok()    { echo -e "${GREEN}[+]${NC} $*"; }
warn()  { echo -e "${YELLOW}[!]${NC} $*"; }
err()   { echo -e "${RED}[x]${NC} $*"; exit 1; }

# в”Ђв”Ђ 1. РџСЂРѕРІРµСЂРєР° РїСЂР°РІ root Рё СЃРёСЃС‚РµРјРЅС‹С… СѓС‚РёР»РёС‚ в”Ђв”Ђ
[[ $EUID -eq 0 ]] || err "Р—Р°РїСѓСЃС‚РёС‚Рµ СѓСЃС‚Р°РЅРѕРІС‰РёРє РѕС‚ РёРјРµРЅРё root: sudo bash install.sh [--grant]"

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
    command -v "$cmd" >/dev/null 2>&1 || { info "РЈСЃС‚Р°РЅРѕРІРєР° $cmd..."; install_pkg "$cmd" ca-certificates; }
done

# РЎРµС‚РµРІР°СЏ РґРёР°РіРЅРѕСЃС‚РёРєР° (MTR / traceroute) РґР»СЏ РІРєР»Р°РґРєРё В«Р”РёР°РіРЅРѕСЃС‚РёРєР°В» (#12)
if ! command -v mtr >/dev/null 2>&1 || ! command -v traceroute >/dev/null 2>&1; then
    info "РЈСЃС‚Р°РЅРѕРІРєР° СѓС‚РёР»РёС‚ СЃРµС‚РµРІРѕР№ РґРёР°РіРЅРѕСЃС‚РёРєРё (mtr, traceroute)..."
    if command -v apt-get >/dev/null 2>&1; then
        install_pkg mtr-tiny traceroute || warn "РќРµ СѓРґР°Р»РѕСЃСЊ СѓСЃС‚Р°РЅРѕРІРёС‚СЊ mtr-tiny / traceroute (РґРёР°РіРЅРѕСЃС‚РёРєР° MTR РїРѕС‚СЂРµР±СѓРµС‚ СЂСѓС‡РЅРѕР№ СѓСЃС‚Р°РЅРѕРІРєРё)"
    else
        install_pkg mtr traceroute || warn "РќРµ СѓРґР°Р»РѕСЃСЊ СѓСЃС‚Р°РЅРѕРІРёС‚СЊ mtr / traceroute (РґРёР°РіРЅРѕСЃС‚РёРєР° MTR РїРѕС‚СЂРµР±СѓРµС‚ СЂСѓС‡РЅРѕР№ СѓСЃС‚Р°РЅРѕРІРєРё)"
    fi
fi

# в”Ђв”Ђ 2. РћРїС‚РёРјРёР·Р°С†РёСЏ СЃРµС‚РµРІРѕРіРѕ СЃС‚РµРєР° СЏРґСЂР° Linux (BBR + Р±СѓС„РµСЂС‹ QUIC/UDP) в”Ђв”Ђ
info "РќР°СЃС‚СЂРѕР№РєР° СЃРµС‚РµРІС‹С… РїР°СЂР°РјРµС‚СЂРѕРІ СЏРґСЂР° (TCP BBR, QUIC/UDP buffers, forwarding)..."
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
ok "РџР°СЂР°РјРµС‚СЂС‹ СЏРґСЂР° РїСЂРёРјРµРЅРµРЅС‹"

# в”Ђв”Ђ 3. РћРїСЂРµРґРµР»РµРЅРёРµ РІРЅРµС€РЅРµРіРѕ IP СЃРµСЂРІРµСЂР° в”Ђв”Ђ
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
info "Р’РЅРµС€РЅРёР№ IP СЃРµСЂРІРµСЂР°: $PUBLIC_IP"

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
    info "Р›РѕРєР°С†РёСЏ СЃРµСЂРІРµСЂР° (ISO): $SERVER_COUNTRY"
fi

# в”Ђв”Ђ 4. Р“РµРЅРµСЂР°С†РёСЏ РїР°СЂРѕР»СЏ Р°РґРјРёРЅРёСЃС‚СЂР°С‚РѕСЂР° (РґР»СЏ РЅРѕРІРѕР№ СѓСЃС‚Р°РЅРѕРІРєРё) в”Ђв”Ђ
IS_FRESH_INSTALL=0
if [[ ! -f "$DATA_DIR/tachyon-ui.yaml" && ! -f "$DATA_DIR/tachyon-ui.json" ]]; then
    IS_FRESH_INSTALL=1
fi
ADMIN_PASS="${ADMIN_PASS:-$(openssl rand -hex 8)}"

# в”Ђв”Ђ 5. РЎРѕР·РґР°РЅРёРµ РєР°С‚Р°Р»РѕРіРѕРІ Рё СѓСЃС‚Р°РЅРѕРІРєР° Р±РёРЅР°СЂРЅС‹С… С„Р°Р№Р»РѕРІ в”Ђв”Ђ
mkdir -p "$INSTALL_DIR" "$DATA_DIR" "$CORE_BIN_DIR"

systemctl stop "${SERVICE_NAME}" 2>/dev/null || true

if [[ -f "$SCRIPT_DIR/tachyon-ui" ]]; then
    cp -f "$SCRIPT_DIR/tachyon-ui" "$BIN_PATH"
    chmod +x "$BIN_PATH"
    ok "РЈСЃС‚Р°РЅРѕРІР»РµРЅ Р±РёРЅР°СЂРЅС‹Р№ С„Р°Р№Р» РїР°РЅРµР»Рё: $BIN_PATH"
elif [[ -f "./tachyon-ui" ]]; then
    cp -f "./tachyon-ui" "$BIN_PATH"
    chmod +x "$BIN_PATH"
    ok "РЈСЃС‚Р°РЅРѕРІР»РµРЅ Р±РёРЅР°СЂРЅС‹Р№ С„Р°Р№Р» РїР°РЅРµР»Рё: $BIN_PATH"
else
    case "$(uname -m)" in
        aarch64|arm64) UI_ARCH="arm64" ;;
        x86_64|amd64)  UI_ARCH="amd64" ;;
        *)             err "РќРµРїРѕРґРґРµСЂР¶РёРІР°РµРјР°СЏ Р°СЂС…РёС‚РµРєС‚СѓСЂР° РґР»СЏ Р°РІС‚РѕР·Р°РіСЂСѓР·РєРё tachyon-ui: $(uname -m). РЎРѕР±РµСЂРёС‚Рµ Р±РёРЅР°СЂРЅРёРє РІСЂСѓС‡РЅСѓСЋ." ;;
    esac
    if [[ -n "${TACHYON_UI_VERSION:-}" ]]; then
        UI_URL="https://github.com/Dushnilin/tachyon-ui/releases/download/${TACHYON_UI_VERSION}/tachyon-ui-linux-${UI_ARCH}.tar.gz"
    else
        UI_URL="https://github.com/Dushnilin/tachyon-ui/releases/latest/download/tachyon-ui-linux-${UI_ARCH}.tar.gz"
    fi
    info "Р‘РёРЅР°СЂРЅС‹Р№ С„Р°Р№Р» tachyon-ui РЅРµ РЅР°Р№РґРµРЅ Р»РѕРєР°Р»СЊРЅРѕ; Р·Р°РіСЂСѓР·РєР° (${UI_ARCH}) СЃ GitHub Releases..."
    TMPUI_DIR=$(mktemp -d)
    if curl -fsSL --retry 3 --connect-timeout 15 "$UI_URL" -o "$TMPUI_DIR/ui.tar.gz" \
        && { tar --no-same-owner --no-same-permissions -xzf "$TMPUI_DIR/ui.tar.gz" -C "$TMPUI_DIR" 2>/dev/null || tar -oxzf "$TMPUI_DIR/ui.tar.gz" -C "$TMPUI_DIR"; }; then
        UI_BIN=$(find "$TMPUI_DIR" -type f -name "tachyon-ui" | head -1)
        if [[ -n "$UI_BIN" ]]; then
            cp -f "$UI_BIN" "$BIN_PATH"
            chmod 0755 "$BIN_PATH"
            rm -rf "$TMPUI_DIR"
            ok "РЈСЃС‚Р°РЅРѕРІР»РµРЅ Р±РёРЅР°СЂРЅС‹Р№ С„Р°Р№Р» РїР°РЅРµР»Рё РёР· GitHub Releases: $BIN_PATH"
        else
            rm -rf "$TMPUI_DIR"
            err "Р‘РёРЅР°СЂРЅС‹Р№ С„Р°Р№Р» tachyon-ui РЅРµ РЅР°Р№РґРµРЅ РІ Р°СЂС…РёРІРµ (${UI_URL}). Р Р°СЃРїР°РєСѓР№С‚Рµ Р°СЂС…РёРІ СЂРµР»РёР·Р° Рё Р·Р°РїСѓСЃС‚РёС‚Рµ: sudo bash install.sh [--grant]"
        fi
    else
        rm -rf "$TMPUI_DIR"
        err "РќРµ СѓРґР°Р»РѕСЃСЊ СЃРєР°С‡Р°С‚СЊ tachyon-ui (${UI_URL}). РџСЂРѕРІРµСЂСЊС‚Рµ РґРѕСЃС‚СѓРї Рє GitHub РёР»Рё СЂР°СЃРїР°РєСѓР№С‚Рµ Р°СЂС…РёРІ СЂРµР»РёР·Р° Рё Р·Р°РїСѓСЃС‚РёС‚Рµ: sudo bash install.sh [--grant]"
    fi
fi

if [[ -f "$SCRIPT_DIR/tachyon-core" ]]; then
    cp -f "$SCRIPT_DIR/tachyon-core" "$CORE_BIN_PATH"
    chmod +x "$CORE_BIN_PATH"
    ok "РЈСЃС‚Р°РЅРѕРІР»РµРЅРѕ СЏРґСЂРѕ tachyon-core РёР· Р°СЂС…РёРІР°: $CORE_BIN_PATH"
elif [[ -f "$SCRIPT_DIR/bin/tachyon-core" ]]; then
    cp -f "$SCRIPT_DIR/bin/tachyon-core" "$CORE_BIN_PATH"
    chmod +x "$CORE_BIN_PATH"
    ok "РЈСЃС‚Р°РЅРѕРІР»РµРЅРѕ СЏРґСЂРѕ tachyon-core РёР· Р°СЂС…РёРІР°: $CORE_BIN_PATH"
else
    info "Р—Р°РіСЂСѓР·РєР° РїРѕСЃР»РµРґРЅРµРіРѕ СЂРµР»РёР·Р° tachyon-core..."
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
        ok "tachyon-core Р·Р°РіСЂСѓР¶РµРЅ"
    else
        warn "РќРµ СѓРґР°Р»РѕСЃСЊ СЃРєР°С‡Р°С‚СЊ tachyon-core Р°РІС‚РѕРјР°С‚РёС‡РµСЃРєРё; РїРѕРјРµСЃС‚РёС‚Рµ РµРіРѕ РІ $CORE_BIN_PATH"
    fi
fi

# в”Ђв”Ђ 6. Р“РµРЅРµСЂР°С†РёСЏ TLS-СЃРµСЂС‚РёС„РёРєР°С‚Р° РґР»СЏ QUIC/TLS РїСЂРѕС‚РѕРєРѕР»РѕРІ (Hysteria2, TUIC, Trojan, AnyTLS) в”Ђв”Ђ
if [[ ! -f "$DATA_DIR/cert.pem" || ! -f "$DATA_DIR/key.pem" ]]; then
    info "Р“РµРЅРµСЂР°С†РёСЏ ECDSA P-256 TLS-СЃРµСЂС‚РёС„РёРєР°С‚Р° ($DATA_DIR/cert.pem)..."
    openssl req -x509 -newkey ec -pkeyopt ec_paramgen_curve:prime256v1 \
        -days 3650 -nodes \
        -keyout "$DATA_DIR/key.pem" \
        -out "$DATA_DIR/cert.pem" \
        -subj "/CN=www.bing.com" >/dev/null 2>&1
    chmod 600 "$DATA_DIR/key.pem"
    chmod 644 "$DATA_DIR/cert.pem"
    ok "TLS-СЃРµСЂС‚РёС„РёРєР°С‚ СЃРіРµРЅРµСЂРёСЂРѕРІР°РЅ"
fi

# в”Ђв”Ђ 7. РЎРѕР·РґР°РЅРёРµ Рё Р·Р°РїСѓСЃРє СЃР»СѓР¶Р±С‹ systemd в”Ђв”Ђ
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

# в”Ђв”Ђ 8. РџРµСЂРІРёС‡РЅР°СЏ РЅР°СЃС‚СЂРѕР№РєР° РїР°СЂРѕР»СЏ, РІРЅРµС€РЅРµРіРѕ IP Рё Р·Р°РїСѓСЃРє СЃР»СѓР¶Р±С‹ в”Ђв”Ђ
if [[ "$IS_FRESH_INSTALL" -eq 1 ]]; then
    TACHYON_ADMIN_USER="admin" \
    TACHYON_ADMIN_PASS="$ADMIN_PASS" \
    TACHYON_LISTEN_PORT="$PANEL_PORT" \
    TACHYON_PUBLIC_HOST="$PUBLIC_IP" \
    TACHYON_CORE_BIN="$CORE_BIN_PATH" \
    TACHYON_SERVER_COUNTRY="$SERVER_COUNTRY" \
    "$BIN_PATH" --reset-creds "$DATA_DIR" \
        && ok "РЈСЃС‚Р°РЅРѕРІР»РµРЅ РїР°СЂРѕР»СЊ Р°РґРјРёРЅРёСЃС‚СЂР°С‚РѕСЂР° Рё РІРЅРµС€РЅРёР№ IP ($PUBLIC_IP)" \
        || warn "РќРµ СѓРґР°Р»РѕСЃСЊ РїСЂРёРјРµРЅРёС‚СЊ РїРµСЂРІРёС‡РЅС‹Рµ РЅР°СЃС‚СЂРѕР№РєРё С‡РµСЂРµР· --reset-creds"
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
info "Р—Р°РїСѓСЃРє СЃР»СѓР¶Р±С‹ ${SERVICE_NAME}..."
systemctl start "${SERVICE_NAME}"

# Р–РґС‘Рј РіРѕС‚РѕРІРЅРѕСЃС‚Рё HTTP-СЃРµСЂРІРµСЂР° РїР°РЅРµР»Рё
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
        ok "РџСЂРѕРІРµСЂРєР° РІС…РѕРґР° СЃ РЅРѕРІС‹Рј РїР°СЂРѕР»РµРј РїСЂРѕР№РґРµРЅР°"
    else
        warn "РђРІС‚РѕРїСЂРѕРІРµСЂРєР° РІС…РѕРґР° /api/login РЅРµ РІРµСЂРЅСѓР»Р° С‚РѕРєРµРЅ; РїСЂРё РЅРµРѕР±С…РѕРґРёРјРѕСЃС‚Рё РІС‹РїРѕР»РЅРёС‚Рµ: tachyon-panel reset-pass"
    fi
fi

# в”Ђв”Ђ 9. РђРІС‚РѕРјР°С‚РёС‡РµСЃРєРѕРµ РѕС‚РєСЂС‹С‚РёРµ РІСЃРµС… РїРѕСЂС‚РѕРІ РІ РјРµР¶СЃРµС‚РµРІРѕРј СЌРєСЂР°РЅРµ (UFW / firewalld / nftables / iptables) в”Ђв”Ђ
OPEN_WEB_PORTS="${OPEN_WEB_PORTS:-0}"
info "РћС‚РєСЂС‹С‚РёРµ РїРѕСЂС‚РѕРІ РїР°РЅРµР»Рё (${PANEL_PORT}/tcp) Рё РІСЃРµС… РїСЂРѕС‚РѕРєРѕР»РѕРІ (8441-8472/tcp+udp)..."

# РР·РІР»РµРєР°РµРј РІСЃРµ РЅР°СЃС‚СЂРѕРµРЅРЅС‹Рµ РїРѕСЂС‚С‹ РёРЅР±Р°СѓРЅРґРѕРІ Рё РѕРїС†РёРѕРЅР°Р»СЊРЅС‹Рµ web-РїРѕСЂС‚С‹ (80/443) РёР· tachyon-ui.yaml / tachyon-ui.json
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
            ok "UFW: РїРѕСЂС‚С‹ ${PANEL_PORT}/tcp Рё 8441:8472 (TCP/UDP) РѕС‚РєСЂС‹С‚С‹"
            [[ ${#WEB_PORTS[@]} -gt 0 ]] && ok "UFW: web-РїРѕСЂС‚С‹ (${WEB_PORTS[*]})/tcp РѕС‚РєСЂС‹С‚С‹"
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
            ok "firewalld: РїРѕСЂС‚С‹ ${PANEL_PORT}/tcp Рё 8441-8472 (TCP/UDP) РѕС‚РєСЂС‹С‚С‹"
            [[ ${#WEB_PORTS[@]} -gt 0 ]] && ok "firewalld: web-РїРѕСЂС‚С‹ (${WEB_PORTS[*]})/tcp РѕС‚РєСЂС‹С‚С‹"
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
        ok "iptables: РїСЂР°РІРёР»Р° СЂР°Р·СЂРµС€РµРЅРёР№ РґР»СЏ ${PANEL_PORT}/tcp Рё 8441:8472 (TCP/UDP) РґРѕР±Р°РІР»РµРЅС‹"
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

# в”Ђв”Ђ 10. РЈСЃС‚Р°РЅРѕРІРєР° CLI-СѓС‚РёР»РёС‚С‹ СѓРїСЂР°РІР»РµРЅРёСЏ `tachyon-panel` в”Ђв”Ђ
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
    echo -e "${GREEN}[+] Web-РїРѕСЂС‚С‹ ${p_http}/tcp Рё ${p_https}/tcp РїСЂРѕРІРµСЂРµРЅС‹/РѕС‚РєСЂС‹С‚С‹ РІ РјРµР¶СЃРµС‚РµРІРѕРј СЌРєСЂР°РЅРµ.${NC}"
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
    base_lbl="${base_path:-"(РєРѕСЂРµРЅСЊ /)"}"

    echo ""
    echo -e "${CYAN}в”Ђв”Ђв”Ђ Tachyon-UI & Core вЂ” РРЅС„РѕСЂРјР°С†РёСЏ в”Ђв”Ђв”Ђ${NC}"
    echo -e "  РЎС‚Р°С‚СѓСЃ СЃР»СѓР¶Р±С‹:     $(systemctl is-active $SERVICE_NAME 2>/dev/null)"
    echo -e "  РџР°РЅРµР»СЊ СѓРїСЂР°РІР»РµРЅРёСЏ: ${GREEN}${panel_url}${NC}"
    if [[ "$tls_mode" == "auto" && "$https_port" -eq 0 ]]; then
        echo -e "  HTTPS (auto TLS):  ${GREEN}https://${display_host}:${port}$(format_base_url_path "$base_path")${NC}"
    fi
    echo -e "  РљР»РёРµРЅС‚СЃРєРёР№ РїРѕСЂС‚Р°Р»: ${GREEN}${sub_url}${NC}"
    echo -e "  Р›РѕРіРёРЅ Р°РґРјРёРЅР°:      ${CYAN}${user}${NC}"
    echo -e "  web_tls_mode:      ${CYAN}${tls_mode}${NC}"
    echo -e "  listen_port:       ${CYAN}${port}${NC}"
    echo -e "  web_http_port:     ${CYAN}${http_port}${NC}"
    echo -e "  web_https_port:    ${CYAN}${https_port}${NC}"
    echo -e "  web_domain:        ${CYAN}${domain:-"(РЅРµ Р·Р°РґР°РЅ)"}${NC}"
    echo -e "  web_base_path:     ${CYAN}${base_lbl}${NC}"
    echo -e "  site_mode:         ${CYAN}${site_mode:-"(РїРѕ СѓРјРѕР»С‡Р°РЅРёСЋ)"}${NC}"
    echo -e "  РљРѕРЅС„РёРіСѓСЂР°С†РёСЏ:      ${CFG_FILE}"
    echo ""
}

reset_creds() {
    read -rp "РќРѕРІС‹Р№ Р»РѕРіРёРЅ Р°РґРјРёРЅРёСЃС‚СЂР°С‚РѕСЂР° [admin]: " new_user
    new_user="${new_user:-admin}"
    read -rp "РќРѕРІС‹Р№ РїР°СЂРѕР»СЊ Р°РґРјРёРЅРёСЃС‚СЂР°С‚РѕСЂР°: " new_pass
    if [[ -z "$new_pass" ]]; then
        echo -e "${RED}РџР°СЂРѕР»СЊ РЅРµ РјРѕР¶РµС‚ Р±С‹С‚СЊ РїСѓСЃС‚С‹Рј.${NC}"
        return 1
    fi
    systemctl stop "$SERVICE_NAME" 2>/dev/null || true
    if TACHYON_ADMIN_USER="$new_user" TACHYON_ADMIN_PASS="$new_pass" \
        "$INSTALL_DIR/tachyon-ui" --reset-creds "$DATA_DIR"; then
        systemctl start "$SERVICE_NAME"
        echo -e "${GREEN}[+] РЈС‡С‘С‚РЅС‹Рµ РґР°РЅРЅС‹Рµ РѕР±РЅРѕРІР»РµРЅС‹: Р»РѕРіРёРЅ=${new_user}${NC}"
    else
        systemctl start "$SERVICE_NAME" 2>/dev/null || true
        echo -e "${RED}[x] РќРµ СѓРґР°Р»РѕСЃСЊ РѕР±РЅРѕРІРёС‚СЊ СѓС‡С‘С‚РЅС‹Рµ РґР°РЅРЅС‹Рµ.${NC}"
        return 1
    fi
}

reset_web_path() {
    if [[ ! -f "$CFG_FILE" ]]; then
        echo -e "${RED}[x] Р¤Р°Р№Р» РєРѕРЅС„РёРіСѓСЂР°С†РёРё РЅРµ РЅР°Р№РґРµРЅ: ${CFG_FILE}${NC}"
        return 1
    fi
    local backup_file
    backup_file="${CFG_FILE}.bak.$(date +%Y%m%d_%H%M%S)"
    cp -f "$CFG_FILE" "$backup_file" || {
        echo -e "${RED}[x] РќРµ СѓРґР°Р»РѕСЃСЊ СЃРѕР·РґР°С‚СЊ Р±СЌРєР°Рї ${backup_file}${NC}"
        return 1
    }
    echo -e "${CYAN}[*] РЎРѕР·РґР°РЅ Р±СЌРєР°Рї РєРѕРЅС„РёРіСѓСЂР°С†РёРё: ${backup_file}${NC}"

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
        echo -e "${RED}[x] РћС€РёР±РєР° РѕР±РЅРѕРІР»РµРЅРёСЏ web_base_path РІ ${CFG_FILE}${NC}"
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
    echo -e "${GREEN}[+] settings.web_base_path, web_domain_only Рё web_tls_mode СЃР±СЂРѕС€РµРЅС‹, СЃР»СѓР¶Р±Р° РїРµСЂРµР·Р°РїСѓС‰РµРЅР°.${NC}"
    echo -e "  РђРґСЂРµСЃ РґРѕСЃС‚СѓРїР°: ${GREEN}${access_url}${NC}"
}

change_port() {
    read -rp "РќРѕРІС‹Р№ РїРѕСЂС‚ РїР°РЅРµР»Рё [2053]: " new_port
    new_port="${new_port:-2053}"
    systemctl stop "$SERVICE_NAME" 2>/dev/null || true
    if [[ -f "$CFG_FILE" ]]; then
        sed -i -E "s/\"listen_port\": *[0-9]+/\"listen_port\": ${new_port}/" "$CFG_FILE"
    fi
    open_fw_tcp_port "${new_port}"
    systemctl start "$SERVICE_NAME"
    echo -e "${GREEN}[+] РџРѕСЂС‚ РїР°РЅРµР»Рё РёР·РјРµРЅС‘РЅ РЅР° ${new_port} Рё РѕС‚РєСЂС‹С‚ РІ С„Р°РµСЂРІРѕР»Рµ.${NC}"
}

update_panel() {
    echo -e "${CYAN}[*] РћР±РЅРѕРІР»РµРЅРёРµ Tachyon-UI РґРѕ РїРѕСЃР»РµРґРЅРµРіРѕ СЂРµР»РёР·Р° РЅР° GitHub...${NC}"
    local ui_arch url tmpdir bin_found
    case "$(uname -m)" in
        aarch64|arm64) ui_arch="arm64" ;;
        *)             ui_arch="amd64" ;;
    esac
    url="https://github.com/Dushnilin/tachyon-ui/releases/latest/download/tachyon-ui-linux-${ui_arch}.tar.gz"
    echo -e "${CYAN}[*] РЎРєР°С‡РёРІР°РЅРёРµ ${url}...${NC}"
    tmpdir=$(mktemp -d)
    if curl -fsSL "$url" -o "$tmpdir/ui.tar.gz" && { tar --no-same-owner --no-same-permissions -xzf "$tmpdir/ui.tar.gz" -C "$tmpdir" 2>/dev/null || tar -oxzf "$tmpdir/ui.tar.gz" -C "$tmpdir"; }; then
        bin_found=$(find "$tmpdir" -type f -name "tachyon-ui" | head -1)
        if [[ -n "$bin_found" ]]; then
            systemctl stop "$SERVICE_NAME" 2>/dev/null || true
            cp -f "$bin_found" "$BIN_PATH"
            chmod 0755 "$BIN_PATH"
            systemctl start "$SERVICE_NAME"
            echo -e "${GREEN}[+] РџР°РЅРµР»СЊ Tachyon-UI СѓСЃРїРµС€РЅРѕ РѕР±РЅРѕРІР»РµРЅР° Рё РїРµСЂРµР·Р°РїСѓС‰РµРЅР°!${NC}"
        else
            echo -e "${RED}[x] Р‘РёРЅР°СЂРЅС‹Р№ С„Р°Р№Р» tachyon-ui РЅРµ РЅР°Р№РґРµРЅ РІ Р°СЂС…РёРІРµ${NC}"
        fi
    else
        echo -e "${RED}[x] РћС€РёР±РєР° СЃРєР°С‡РёРІР°РЅРёСЏ ${url}${NC}"
    fi
    rm -rf "$tmpdir"
}

update_core() {
    echo -e "${CYAN}[*] РџРѕРёСЃРє РїРѕСЃР»РµРґРЅРµРіРѕ СЂРµР»РёР·Р° Dushnilin/tachyon-core РЅР° GitHub...${NC}"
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
    echo -e "${CYAN}[*] РЎРєР°С‡РёРІР°РЅРёРµ ${url}...${NC}"
    tmpdir=$(mktemp -d)
    if ! curl -fsSL "$url" -o "$tmpdir/core.tar.gz" && [[ -n "$alt_arch" ]]; then
        url="https://github.com/Dushnilin/tachyon-core/releases/download/${tag}/tachyon-core-${alt_arch}-${tag}.tar.gz"
        echo -e "${CYAN}[*] РџСЂРѕР±СѓРµРј Р·Р°РїР°СЃРЅРѕР№ Р°СЂС…РёРІ ${url}...${NC}"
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
            echo -e "${GREEN}[+] Р”РІРёР¶РѕРє tachyon-core СѓСЃРїРµС€РЅРѕ РѕР±РЅРѕРІР»С‘РЅ РґРѕ ${tag} Рё РїРµСЂРµР·Р°РїСѓС‰РµРЅ!${NC}"
        fi
    else
        echo -e "${RED}[x] РћС€РёР±РєР° СЃРєР°С‡РёРІР°РЅРёСЏ СЂРµР»РёР·Р° ${tag}${NC}"
    fi
    rm -rf "$tmpdir"
}

case "${1:-}" in
    status)         systemctl status "$SERVICE_NAME" --no-pager ;;
    start)          systemctl start "$SERVICE_NAME" && echo -e "${GREEN}[+] Р—Р°РїСѓС‰РµРЅРѕ${NC}" ;;
    stop)           systemctl stop "$SERVICE_NAME" && echo -e "${YELLOW}[!] РћСЃС‚Р°РЅРѕРІР»РµРЅРѕ${NC}" ;;
    restart)        systemctl restart "$SERVICE_NAME" && echo -e "${GREEN}[+] РџРµСЂРµР·Р°РїСѓС‰РµРЅРѕ${NC}" ;;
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
        echo -e "${CYAN}в•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђ${NC}"
        echo -e "  ${GREEN}Tachyon-UI CLI${NC} вЂ” РЈРїСЂР°РІР»РµРЅРёРµ РїР°РЅРµР»СЊСЋ Рё СЏРґСЂРѕРј"
        echo -e "${CYAN}в•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђ${NC}"
        echo "  1) РџРѕРєР°Р·Р°С‚СЊ СЃСЃС‹Р»РєРё Рё СЃС‚Р°С‚СѓСЃ (info)"
        echo "  2) РџРµСЂРµР·Р°РїСѓСЃС‚РёС‚СЊ РїР°РЅРµР»СЊ Рё СЏРґСЂРѕ (restart)"
        echo "  3) РџСЂРѕСЃРјРѕС‚СЂ Р»РѕРіРѕРІ РІ СЂРµР°Р»СЊРЅРѕРј РІСЂРµРјРµРЅРё (logs)"
        echo "  4) РЎР±СЂРѕСЃРёС‚СЊ Р»РѕРіРёРЅ Рё РїР°СЂРѕР»СЊ Р°РґРјРёРЅРёСЃС‚СЂР°С‚РѕСЂР° (reset-pass)"
        echo "  5) РЎР±СЂРѕСЃРёС‚СЊ СЃРєСЂС‹С‚С‹Р№ РїСѓС‚СЊ РїР°РЅРµР»Рё web_base_path (reset-path)"
        echo "  6) РР·РјРµРЅРёС‚СЊ РїРѕСЂС‚ РїР°РЅРµР»Рё (set-port)"
        echo "  7) РћС‚РєСЂС‹С‚СЊ РїРѕСЂС‚С‹ 80/tcp Рё 443/tcp РІ С„Р°РµСЂРІРѕР»Рµ (open-web-ports)"
        echo "  8) РћР±РЅРѕРІРёС‚СЊ РґРІРёР¶РѕРє tachyon-core СЃ GitHub (update-core)"
        echo "  9) РћР±РЅРѕРІРёС‚СЊ РїР°РЅРµР»СЊ tachyon-ui СЃ GitHub (update-panel)"
        echo " 10) РћСЃС‚Р°РЅРѕРІРёС‚СЊ СЃР»СѓР¶Р±Сѓ (stop)"
        echo " 11) Р Р°СЃС€РёСЂРµРЅРЅРѕРµ РјРµРЅСЋ СѓРїСЂР°РІР»РµРЅРёСЏ (ctl menu)"
        echo "  0) Р’С‹С…РѕРґ"
        echo ""
        read -rp "Р’С‹Р±РµСЂРёС‚Рµ РґРµР№СЃС‚РІРёРµ [0-11]: " choice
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

# в”Ђв”Ђ 11. РС‚РѕРіРѕРІС‹Р№ РѕС‚С‡С‘С‚ в”Ђв”Ђ
echo ""
echo "в•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђ"
ok "Tachyon-UI + Tachyon Core СѓСЃРїРµС€РЅРѕ СѓСЃС‚Р°РЅРѕРІР»РµРЅС‹ Рё Р·Р°РїСѓС‰РµРЅС‹!"
echo "в•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђ"
echo ""
echo -e "  РџР°РЅРµР»СЊ СѓРїСЂР°РІР»РµРЅРёСЏ:     ${CYAN}http://${DISPLAY_HOST}:${PANEL_PORT}${NC}"
echo -e "  РЎС‚СЂР°РЅРёС†Р° РїРѕРґРїРёСЃРєРё:     ${CYAN}http://${DISPLAY_HOST}:${PANEL_PORT}/sub/tachyon-all${NC}"
echo -e "  Р›РѕРіРёРЅ:                 ${CYAN}admin${NC}"
if [[ "$IS_FRESH_INSTALL" -eq 1 ]]; then
echo -e "  РџР°СЂРѕР»СЊ:                ${GREEN}${ADMIN_PASS}${NC}"
else
echo -e "  РџР°СЂРѕР»СЊ:                ${YELLOW}(СЃРѕС…СЂР°РЅС‘РЅ СЃСѓС‰РµСЃС‚РІСѓСЋС‰РёР№ РёР· $DATA_DIR/tachyon-ui.yaml)${NC}"
fi
echo ""
echo -e "  РћС‚РєСЂС‹С‚С‹Рµ РїРѕСЂС‚С‹:        ${GREEN}${PANEL_PORT}/tcp (РїР°РЅРµР»СЊ), 8441-8472/tcp+udp (32 РїСЂРѕС‚РѕРєРѕР»Р°)${NC}"
echo -e "  CLI-РјРµРЅСЋ СѓРїСЂР°РІР»РµРЅРёСЏ:   ${GREEN}tachyon-panel${NC} (РёР»Рё tachyon-panel {info|restart|logs|reset-pass|reset-path|set-port|open-web-ports})"
echo -e "  РљР°С‚Р°Р»РѕРі СѓСЃС‚Р°РЅРѕРІРєРё:     ${INSTALL_DIR}"
echo -e "  РљР°С‚Р°Р»РѕРі РґР°РЅРЅС‹С…:        ${DATA_DIR}"
echo -e "  Р‘РёРЅР°СЂРЅС‹Р№ С„Р°Р№Р» СЏРґСЂР°:    ${CORE_BIN_PATH}"
echo -e "  РЈРїСЂР°РІР»РµРЅРёРµ СЃР»СѓР¶Р±РѕР№:    systemctl {status|restart|stop} ${SERVICE_NAME}"
echo ""
echo "в•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђв•ђ"
