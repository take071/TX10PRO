#!/bin/bash
# Instala o keymap tx10pro.toml (protocolo necx) e o serviço systemd no cartão SD armbi_root
set -e
REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PART=$(lsblk -rn -o PATH,LABEL | awk '$2=="armbi_root" {print $1; exit}')
[ -b "$PART" ] || { echo "Partição armbi_root não encontrada."; exit 1; }

sudo mkdir -p /mnt/tx10 && sudo mount "$PART" /mnt/tx10
trap 'sync; sudo umount /mnt/tx10 2>/dev/null; sudo rmdir /mnt/tx10 2>/dev/null' EXIT

R=/mnt/tx10
sudo sed -i '/^overlays=/d' $R/boot/armbianEnv.txt
sudo mkdir -p $R/etc/rc_keymaps
sudo cp "$REPO_DIR/configs/tx10pro.toml" $R/etc/rc_keymaps/tx10pro.toml
sudo cp "$REPO_DIR/configs/99-ir-protocols.rules" $R/etc/udev/rules.d/99-ir-protocols.rules
sudo cp "$REPO_DIR/configs/tx10-ir-keymap.service" $R/etc/systemd/system/tx10-ir-keymap.service
sudo ln -sf /etc/systemd/system/tx10-ir-keymap.service $R/etc/systemd/system/multi-user.target.wants/tx10-ir-keymap.service

echo "Keymap IR tx10pro.toml instalado com sucesso!"
