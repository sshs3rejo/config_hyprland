#!/usr/bin/env bash
# Idempotent ThinkPad T480 tuning script for Arch Linux / CachyOS.
set -euo pipefail

if [ "${EUID:-$(id -u)}" -ne 0 ]; then
    echo "Erro: execute com sudo (ex.: sudo bash $0)." >&2
    exit 1
fi

if [ ! -f /etc/arch-release ]; then
    echo "Erro: este script foi feito para Arch Linux / CachyOS." >&2
    exit 1
fi

echo "==> 1/4 Limpando cache antigo do pacman e ativando paccache.timer"
if command -v paccache >/dev/null 2>&1; then
    paccache -r || true
    systemctl enable --now paccache.timer
else
    echo "Aviso: paccache não encontrado (instale pacman-contrib)." >&2
fi

echo "==> 2/4 Instalando throttled, intel-media-driver e libva-utils"
pacman -S --needed --noconfirm throttled intel-media-driver libva-utils
systemctl enable --now throttled.service

echo "==> 3/4 Configurando limite de carga das baterias (60%-80%)"
cat > /etc/systemd/system/thinkpad-battery-threshold.service <<'EOF'
[Unit]
Description=ThinkPad battery charge thresholds (60-80%%)
After=multi-user.target

[Service]
Type=oneshot
RemainAfterExit=yes
ExecStart=/usr/bin/sh -c 'set -eu; for b in /sys/class/power_supply/BAT*; do [ -e "$b/charge_control_start_threshold" ] && [ -e "$b/charge_control_end_threshold" ] || continue; echo 0 > "$b/charge_control_start_threshold"; echo 80 > "$b/charge_control_end_threshold"; echo 60 > "$b/charge_control_start_threshold"; done'

[Install]
WantedBy=multi-user.target
EOF
systemctl daemon-reload
systemctl enable thinkpad-battery-threshold.service
systemctl restart thinkpad-battery-threshold.service

echo "==> 4/4 Configurando scx_loader (scx_bpfland / Auto)"
if command -v scx_bpfland >/dev/null 2>&1 && [ -f /usr/lib/systemd/system/scx_loader.service ]; then
    mkdir -p /etc/scx_loader
    if [ ! -f /etc/scx_loader/config.toml ]; then
        cat > /etc/scx_loader/config.toml <<'EOF'
default_sched = "scx_bpfland"
default_mode = "Auto"
EOF
        systemctl enable scx_loader.service
        systemctl restart scx_loader.service
    else
        echo "Info: /etc/scx_loader/config.toml já existe; preservando."
        systemctl enable --now scx_loader.service
    fi
else
    echo "Aviso: scx_bpfland ou scx_loader.service não encontrado; pulando." >&2
fi

echo
echo "=== RESUMO ==="
echo "--- Cache do pacman ---"
du -sh /var/cache/pacman/pkg 2>/dev/null || true
echo "--- Thresholds das baterias ---"
head -n1 /sys/class/power_supply/BAT*/charge_control_*_threshold 2>/dev/null || true
echo "--- Serviços ---"
for u in throttled.service scx_loader.service paccache.timer thinkpad-battery-threshold.service; do
    printf "%s: %s / %s\n" "$u" "$(systemctl is-enabled "$u" 2>&1 || true)" "$(systemctl is-active "$u" 2>&1 || true)"
done
echo "--- Intel VA-API (iHD) ---"
LIBVA_DRIVER_NAME=iHD vainfo 2>&1 | head -n 15 || true
