#!/usr/bin/env bash
# Funcoes comuns de seguranca para os scripts do projeto TX10PRO.
# Uso: source "$(dirname "${BASH_SOURCE[0]}")/lib/common.sh"

die()  { echo "ERRO: $*" >&2; exit 1; }
info() { echo "[tx10] $*"; }

need_cmd() {
  local c
  for c in "$@"; do
    command -v "$c" >/dev/null 2>&1 || die "comando ausente: $c"
  done
}

# Garante que $1 e um dispositivo de BLOCO, removivel, menor que $2 bytes
# (padrao 70 GB) e que NAO contem o sistema do PC.
require_removable_block_dev() {
  local dev="$1" max="${2:-70000000000}" size rm_flag
  [ -b "$dev" ] || die "$dev nao e um dispositivo de bloco (cartao conectado?)"
  rm_flag="$(lsblk -dn -o RM "$dev" | tr -d ' ')"
  [ "$rm_flag" = "1" ] || die "$dev nao e removivel; recusando por seguranca"
  size="$(lsblk -bdn -o SIZE "$dev")"
  [ "$size" -lt "$max" ] || die "$dev tem $size bytes, grande demais para um cartao SD"
  if lsblk -nr -o MOUNTPOINT "$dev" | grep -qx '/'; then
    die "$dev contem o sistema do PC"
  fi
}

# Caminho da particao N de um dispositivo (sda -> sda1, mmcblk0 -> mmcblk0p1).
part_path() {
  case "$1" in
    *[0-9]) echo "${1}p$2" ;;
    *)      echo "${1}$2" ;;
  esac
}
