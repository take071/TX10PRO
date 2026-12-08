#!/bin/bash
# RODA NA TV BOX (como root). SO LE a particao "env" da eMMC, valida o CRC32 e
# imprime as variaveis do U-Boot (bootcmd, boot_normal, boot_recovery...).
# Formato observado: 4 bytes de CRC32 (little-endian) + dados; o CRC cobre os
# bytes 4..N-1 (os dados comecam com um byte nulo). Tamanho observado: 131072.
set -u
E=""
for d in /dev/mmcblk?; do [ -b "${d}boot0" ] && E="$d"; done
P=""
for p in "${E}"p*; do [ "$(lsblk -no PARTLABEL "$p" 2>/dev/null)" = "env" ] && P="$p"; done
[ -n "$P" ] || { echo "particao env nao encontrada"; exit 1; }
dd if="$P" of=/tmp/env.bin bs=1M count=1 status=none
A="$(head -c4 /tmp/env.bin | od -An -tx1 | tr -d ' \n')"
N=0
for S in 4096 8192 16384 32768 65536 131072 262144 524288 1048576; do
  B="$(head -c $S /tmp/env.bin | tail -c +5 | gzip -c | tail -c8 | head -c4 | od -An -tx1 | tr -d ' \n')"
  [ "$A" = "$B" ] && { N=$S; break; }
done
echo "crc armazenado=$A tamanho=$N"
[ "$N" != 0 ] || { echo "CRC nao confere"; exit 1; }
tail -c +5 /tmp/env.bin | head -c $((N-4)) | tr '\0' '\n' | grep -v '^$'
