#!/usr/bin/env bash
# Grava a imagem base (Armbian X96Q LPDDR3, Debian bookworm, kernel 6.12.64)
# DIRETO no cartao SD, sem salvar nada no PC (curl | xzcat | dd).
# ATENCAO: apaga TODO o conteudo do dispositivo informado.
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib/common.sh
source "$here/lib/common.sh"

URL_DEFAULT="https://github.com/sicXnull/armbian-build/releases/download/v24.8.0-trunk.425/Armbian-unofficial_26.02.0-trunk_X96q-v1-3_bookworm_current_6.12.64_minimal.img.xz"
DEV=""; URL="$URL_DEFAULT"; YES=0

usage() {
  cat <<USO
Uso: $0 --dev /dev/sdX [--url URL_DA_IMAGEM.img.xz] [--yes]
  --dev   cartao SD (obrigatorio; sem valor padrao de proposito)
  --url   imagem .img.xz (padrao: Armbian X96Q LPDDR3 minimal)
  --yes   nao pedir confirmacao (use com cuidado)
Recomendado: cartao de 8 GB ou mais, de marca conhecida.
USO
}

while [ $# -gt 0 ]; do
  case "$1" in
    --dev) DEV="${2:-}"; shift 2 ;;
    --url) URL="${2:-}"; shift 2 ;;
    --yes) YES=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) usage; die "argumento desconhecido: $1" ;;
  esac
done
[ -n "$DEV" ] || { usage; die "informe --dev"; }

need_cmd curl xzcat dd lsblk sudo
require_removable_block_dev "$DEV"
lsblk -o NAME,SIZE,MODEL,TRAN "$DEV"

if [ "$YES" != 1 ]; then
  read -rp "Isto APAGA TUDO em $DEV. Digite o caminho do dispositivo para confirmar: " r
  [ "$r" = "$DEV" ] || die "cancelado"
fi

sudo umount "${DEV}"* 2>/dev/null || true
curl -fL "$URL" | xzcat | sudo dd of="$DEV" bs=4M conv=fsync status=progress
sync
info "Gravado em $DEV. No primeiro boot o Armbian expande o sistema de arquivos sozinho."
info "Sem teclado? Veja configs/not_logged_in_yet.example (configuracao automatica do primeiro login)."
