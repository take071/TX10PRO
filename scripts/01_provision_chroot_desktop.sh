#!/bin/bash
set -e
DEV="${1:-/dev/sda1}"
USER_NAME="${2:-take}"
MNT="/mnt/tx10"
[ -b "$DEV" ] || { echo "Dispositivo $DEV nao encontrado."; exit 1; }
sudo mkdir -p "$MNT" && sudo mount "$DEV" "$MNT"
trap "sudo umount $MNT/sys $MNT/proc $MNT/dev 2>/dev/null; sudo umount $MNT 2>/dev/null; sudo rmdir $MNT 2>/dev/null" EXIT
sudo mount --bind /dev "$MNT/dev" && sudo mount --bind /proc "$MNT/proc" && sudo mount --bind /sys "$MNT/sys"
sudo rm -f "$MNT/etc/resolv.conf"
printf "nameserver 1.1.1.1
nameserver 8.8.8.8
" | sudo tee "$MNT/etc/resolv.conf" >/dev/null
sudo chroot "$MNT" /bin/bash -c "export DEBIAN_FRONTEND=noninteractive; apt-get update && apt-get install -y --no-install-recommends xorg xfce4 lightdm lightdm-gtk-greeter dbus-x11 firefox-esr network-manager network-manager-gnome bluez blueman bluez-obexd ir-keytable xdotool xbindkeys evtest input-utils device-tree-compiler locales && sed -i "s/^# *pt_BR.UTF-8/pt_BR.UTF-8/" /etc/locale.gen && locale-gen && update-locale LANG=pt_BR.UTF-8 && (id -u $USER_NAME >/dev/null 2>&1 || useradd -m -s /bin/bash -G sudo,video,audio,input,plugdev $USER_NAME) && mkdir -p /etc/lightdm/lightdm.conf.d && printf "[Seat:*]
autologin-user=
autologin-user-timeout=0
" "$USER_NAME" > /etc/lightdm/lightdm.conf.d/50-autologin.conf && rm -f /root/.not_logged_in_yet"
sudo rm -f "$MNT/etc/resolv.conf" && sudo ln -sf /run/systemd/resolve/stub-resolv.conf "$MNT/etc/resolv.conf"
sync && echo "Provisionamento chroot ARM64 concluido!"
