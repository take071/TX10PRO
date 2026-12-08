#!/bin/bash
# RODA NA TV BOX (como root). SO LE a eMMC: gera backups comprimidos em /root/backup
# do cabecalho (primeiros 36 MB: GPT + boot0/bootloader original), das particoes
# eMMC boot0/boot1 e das particoes pequenas (< 64 MB). Nao grava na eMMC.
set -u
E=""
for d in /dev/mmcblk?; do [ -b "${d}boot0" ] && E="$d"; done
[ -n "$E" ] || { echo "eMMC nao encontrada"; exit 1; }
BK=/root/backup; mkdir -p "$BK"
echo "=== saude"; for f in name manfid oemid date rev life_time pre_eol_info; do
  printf '%s: ' "$f"; cat "/sys/block/$(basename "$E")/device/$f" 2>/dev/null || echo n/a; done
echo "=== tabela de particoes"; lsblk -o NAME,SIZE,TYPE,PARTLABEL,FSTYPE "$E"
echo "=== backups"
dd if="$E" bs=512 count=73728 status=none | gzip -1 > "$BK/cabecalho_36MB_gpt_boot0.img.gz" && echo "ok cabecalho"
for b in 0 1; do
  dd if="${E}boot$b" bs=1M status=none | gzip -1 > "$BK/emmc_boot$b.img.gz" && echo "ok emmc_boot$b"
done
for p in "${E}"p*; do
  lab="$(lsblk -no PARTLABEL "$p")"; sz="$(lsblk -bno SIZE "$p")"
  [ -n "$lab" ] && [ "$sz" -lt 67108864 ] || continue
  dd if="$p" bs=1M status=none | gzip -1 > "$BK/$lab.img.gz" && echo "ok $lab"
done
ls -l "$BK"; df -h /root | tail -1
