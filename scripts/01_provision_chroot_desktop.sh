#!/usr/bin/env bash
set -euo pipefail

# Provisiona ambiente gráfico XFCE4, Firefox ESR, Bluetooth, IR e locale pt_BR.UTF-8
# em um cartão SD Armbian ARM64 a partir de um host Fedora x86_64 via qemu-user-static.

SD_PART="${1:-/dev/sda1}"
MOUNT_DIR="/tmp/sd_linux"
TARGET_USER="${2:-take}"

if [[ ! -b "$SD_PART" ]]; then
  echo "Erro: partição $SD_PART não encontrada."
  exit 1
fi

mkdir -p "$MOUNT_DIR"
mountpoint -q "$MOUNT_DIR" || sudo mount "$SD_PART" "$MOUNT_DIR"

cleanup() {
  sudo ln -sf /run/systemd/resolve/stub-resolv.conf "$MOUNT_DIR/etc/resolv.conf" || true
  sudo umount -lf "$MOUNT_DIR/dev/pts" "$MOUNT_DIR/dev" "$MOUNT_DIR/proc" "$MOUNT_DIR/sys" 2>/dev/null || true
  sync
  sudo umount -lf "$MOUNT_DIR" 2>/dev/null || true
  rmdir "$MOUNT_DIR" 2>/dev/null || true
}
trap cleanup EXIT

sudo mount --bind /dev "$MOUNT_DIR/dev"
sudo mount --bind /dev/pts "$MOUNT_DIR/dev/pts"
sudo mount -t proc proc "$MOUNT_DIR/proc"
sudo mount -t sysfs sysfs "$MOUNT_DIR/sys"

# Workaround: /etc/resolv.conf no Armbian é um symlink para stub-resolv.conf (inexistente no chroot).
sudo rm -f "$MOUNT_DIR/etc/resolv.conf"
printf "nameserver 1.1.1.1\nnameserver 8.8.8.8\n" | sudo tee "$MOUNT_DIR/etc/resolv.conf" > /dev/null

sudo chroot "$MOUNT_DIR" /bin/bash -c "
  export DEBIAN_FRONTEND=noninteractive
  apt-get update
  apt-get install -y --no-install-recommends \
    xorg xfce4 xfce4-terminal lightdm lightdm-gtk-greeter \
    firefox-esr dbus-x11 network-manager network-manager-gnome \
    bluez blueman ir-keytable xdotool locales

  sed -i 's/^# *pt_BR.UTF-8/pt_BR.UTF-8/' /etc/locale.gen
  locale-gen
  update-locale LANG=pt_BR.UTF-8

  mkdir -p /etc/lightdm/lightdm.conf.d
  printf '[Seat:*]\nautologin-user=${TARGET_USER}\nautologin-user-timeout=0\n' > /etc/lightdm/lightdm.conf.d/50-autologin.conf

  systemctl enable bluetooth
  apt-get clean
"

echo "Provisionamento concluído com sucesso em $SD_PART!"
