#!/bin/bash
# Monta automaticamente a partição armbi_root e inspeciona o nó IR no DTB do Allwinner H313
set -e
PART=$(lsblk -rn -o PATH,LABEL | awk '$2=="armbi_root" {print $1; exit}')
[ -b "$PART" ] || { echo "Partição armbi_root não encontrada."; exit 1; }

sudo mkdir -p /mnt/tx10 && sudo mount "$PART" /mnt/tx10
trap 'sudo umount /mnt/tx10 2>/dev/null; sudo rmdir /mnt/tx10 2>/dev/null' EXIT

DTB=$(find /mnt/tx10/boot/dtb* -name "sun50i-h313-x96q-lpddr3.dtb" | head -n 1)
echo "DTB encontrado: $DTB"
sudo chroot /mnt/tx10 dtc -I dtb -O dts "${DTB#/mnt/tx10}" 2>/dev/null | grep -A 15 -E "ir@|ir-receiver|r_ir"
