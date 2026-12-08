#!/bin/bash
set -e
REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
USER_NAME="${1:-user}"
PART=$(lsblk -rn -o PATH,LABEL | awk "\$2=="armbi_root" {print \$1; exit}")
[ -b "$PART" ] || { echo "Particao armbi_root nao encontrada."; exit 1; }
sudo mkdir -p /mnt/tx10 && sudo mount "$PART" /mnt/tx10
trap "sync; sudo umount /mnt/tx10 2>/dev/null; sudo rmdir /mnt/tx10 2>/dev/null" EXIT
R=/mnt/tx10
sudo cp "$REPO_DIR/scripts/tx10-mouse.sh" "$R/usr/local/bin/tx10-mouse.sh" && sudo chmod +x "$R/usr/local/bin/tx10-mouse.sh"
USER_HOME="$R/home/$USER_NAME"
sudo mkdir -p "$USER_HOME/.config/autostart"
sudo cp "$REPO_DIR/configs/xbindkeysrc" "$USER_HOME/.xbindkeysrc"
sudo cp "$REPO_DIR/configs/xbindkeys.desktop" "$USER_HOME/.config/autostart/xbindkeys.desktop"
sudo chroot "$R" chown -R "$USER_NAME:$USER_NAME" "/home/$USER_NAME/.xbindkeysrc" "/home/$USER_NAME/.config"
echo "Controle IR + Mouse (xbindkeys) configurado para $USER_NAME!"
