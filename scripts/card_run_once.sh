#!/usr/bin/env bash
# Instala um script como servico "roda uma vez no boot" DENTRO do cartao montado.
# O script roda como root NA TV BOX; a saida vai para /root/tx10-<nome>.log no
# cartao e um aviso aparece na TV (tty1). Padrao usado em todos os diagnosticos.
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib/common.sh
source "$here/lib/common.sh"

ROOT=""; SCRIPT=""; NAME=""; DELAY=25; AGAIN=0
usage() {
  cat <<USO
Uso: $0 --root /mnt/tx10 --script arquivo.sh [--name nome] [--delay 25] [--again]
  --root   raiz do Linux do cartao, ja montada (particao 'armbi_root')
  --script script a executar na box
  --name   nome do servico (letras, numeros, - e _)
  --delay  segundos de espera apos o boot (padrao 25)
  --again  permite rodar de novo (remove a marca de 'ja executado')
Depois de rodar na box, leia: <raiz>/root/tx10-<nome>.log
USO
}
while [ $# -gt 0 ]; do
  case "$1" in
    --root) ROOT="${2:-}"; shift 2 ;;
    --script) SCRIPT="${2:-}"; shift 2 ;;
    --name) NAME="${2:-}"; shift 2 ;;
    --delay) DELAY="${2:-}"; shift 2 ;;
    --again) AGAIN=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) usage; die "argumento desconhecido: $1" ;;
  esac
done
[ -d "$ROOT/etc/systemd/system" ] || die "'$ROOT' nao parece a raiz de um Linux montado"
[ -f "$SCRIPT" ] || die "script nao encontrado: $SCRIPT"
[ -n "$NAME" ] || NAME="$(basename "$SCRIPT" .sh)"
NAME="$(echo "$NAME" | tr -c 'A-Za-z0-9_\n-' '_' | tr -d '\n')"
need_cmd sudo install

sudo mkdir -p "$ROOT/usr/local/sbin"
sudo install -m 0755 "$SCRIPT" "$ROOT/usr/local/sbin/tx10-$NAME.sh"

sudo tee "$ROOT/usr/local/sbin/tx10-$NAME-run.sh" >/dev/null <<WRAP
#!/bin/bash
M=/root/.tx10-$NAME.done
[ -f "\$M" ] && exit 0
sleep $DELAY
/usr/local/sbin/tx10-$NAME.sh >/root/tx10-$NAME.log 2>&1
rc=\$?
touch "\$M"
sync
echo "[TX10] $NAME terminou (codigo \$rc). Log: /root/tx10-$NAME.log" > /dev/tty1 2>/dev/null
sync
WRAP
sudo chmod 0755 "$ROOT/usr/local/sbin/tx10-$NAME-run.sh"

sudo tee "$ROOT/etc/systemd/system/tx10-$NAME.service" >/dev/null <<UNIT
[Unit]
Description=TX10PRO tarefa unica: $NAME
After=local-fs.target

[Service]
Type=simple
ExecStart=/usr/local/sbin/tx10-$NAME-run.sh

[Install]
WantedBy=multi-user.target
UNIT

sudo mkdir -p "$ROOT/etc/systemd/system/multi-user.target.wants"
sudo ln -sf "/etc/systemd/system/tx10-$NAME.service" "$ROOT/etc/systemd/system/multi-user.target.wants/tx10-$NAME.service"
[ "$AGAIN" = 1 ] && sudo rm -f "$ROOT/root/.tx10-$NAME.done"
sync
info "Servico tx10-$NAME instalado em $ROOT. Ligue a box e depois leia $ROOT/root/tx10-$NAME.log"
