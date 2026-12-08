#!/usr/bin/env bash
# Instala o modulo ssv6x5x.ko no cartao montado, bloqueia os modulos Unisoc que
# conflitam e agenda um log do Wi-Fi para ler depois do primeiro boot.
# NAO testado em hardware: o chip desta placa (SDIO 5356:6031) nao e o do relato original (3030:3030).
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib/common.sh
source "$here/lib/common.sh"

ROOT=""; KO=""; KVER="6.12.64-current-sunxi64"
usage() { echo "Uso: $0 --root /mnt/tx10 --ko caminho/ssv6x5x.ko [--kver $KVER]"; }
while [ $# -gt 0 ]; do
  case "$1" in
    --root) ROOT="${2:-}"; shift 2 ;;
    --ko)   KO="${2:-}"; shift 2 ;;
    --kver) KVER="${2:-}"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) usage; die "argumento desconhecido: $1" ;;
  esac
done
[ -d "$ROOT/lib/modules/$KVER" ] || die "kernel $KVER nao encontrado em $ROOT/lib/modules"
[ -f "$KO" ] || die "modulo nao encontrado: $KO"
need_cmd sudo depmod

# confere o vermagic antes de instalar
VM="$(grep -a -o 'vermagic=[^[:cntrl:]]*' "$KO" | head -1 | cut -d= -f2- || true)"
case "$VM" in
  "$KVER "*) : ;;
  *) die "vermagic do modulo ('$VM') nao bate com o kernel $KVER" ;;
esac

sudo mkdir -p "$ROOT/lib/modules/$KVER/extra"
sudo cp "$KO" "$ROOT/lib/modules/$KVER/extra/ssv6x5x.ko"
sudo depmod -b "$ROOT" -a "$KVER"

sudo tee "$ROOT/etc/modprobe.d/tx10-nouwe.conf" >/dev/null <<'BL'
# Bloqueia o driver Unisoc (chip errado) para o ssv6x5x assumir o Wi-Fi.
blacklist sprdwl_ng
blacklist uwe5622_bsp_sdio
blacklist sprdbt_tty
install sprdwl_ng /bin/true
install uwe5622_bsp_sdio /bin/true
install sprdbt_tty /bin/true
BL
[ -f "$ROOT/etc/modules" ] && sudo sed -i '/^sprdbt_tty$/d' "$ROOT/etc/modules"
sudo ln -sf /dev/null "$ROOT/etc/systemd/system/aw859a-wifi.service"
sudo ln -sf /dev/null "$ROOT/etc/systemd/system/aw859a-bluetooth.service"
echo ssv6x5x | sudo tee "$ROOT/etc/modules-load.d/ssv6x5x.conf" >/dev/null

tmp="$(mktemp)"
cat >"$tmp" <<'LOG'
#!/bin/bash
dmesg | grep -iE "ssv|sdio|mmc3"
echo ---
lsmod | grep -iE "ssv|cfg80211|mac80211"
echo ---
ip link
iw dev 2>&1
LOG
"$here/card_run_once.sh" --root "$ROOT" --script "$tmp" --name ssvlog --delay 60 --again
rm -f "$tmp"
sync
info "Instalado. Apos ligar a box, leia $ROOT/root/tx10-ssvlog.log"
info "Para desfazer: remova $ROOT/etc/modprobe.d/tx10-nouwe.conf e os links aw859a-*.service em $ROOT/etc/systemd/system"
