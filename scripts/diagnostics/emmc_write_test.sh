#!/bin/bash
# RODA NA TV BOX (como root), por exemplo via scripts/card_run_once.sh.
# Testa se a eMMC interna realmente GRAVA: escreve 1 MB aleatorio na particao
# de rotulo exato "empty", le de volta sem cache, compara e RESTAURA o original.
# Tambem imprime protecoes de escrita e indicadores de desgaste (EXT_CSD).
set -u
E=""
for d in /dev/mmcblk?; do [ -b "${d}boot0" ] && E="$d"; done
[ -n "$E" ] || { echo "eMMC (mmcblkXboot0) nao encontrada"; exit 1; }
P=""
for p in "${E}"p*; do
  [ "$(lsblk -no PARTLABEL "$p" 2>/dev/null)" = "empty" ] && P="$p"
done
[ -n "$P" ] || { echo "particao 'empty' nao encontrada; NADA foi gravado"; exit 1; }
echo "eMMC: $E | particao de teste: $P"

echo "--- flags somente-leitura"
for f in /sys/block/$(basename "$E")/ro /sys/block/$(basename "$E")/$(basename "$P")/ro; do
  echo "$f: $(cat "$f" 2>/dev/null)"
done

echo "--- EXT_CSD (indices 171,173,174,267,268,269)"
mountpoint -q /sys/kernel/debug || mount -t debugfs none /sys/kernel/debug 2>/dev/null
L="$(cat /sys/kernel/debug/mmc*/mmc*/ext_csd 2>/dev/null | tr -d '\n ' | head -c 1024)"
if [ "${#L}" -ge 1000 ]; then
  for pair in "USER_WP:171" "BOOT_WP:173" "BOOT_WP_STATUS:174" "PRE_EOL_INFO:267" "LIFE_TIME_A:268" "LIFE_TIME_B:269"; do
    n="${pair%%:*}"; i="${pair##*:}"
    echo "$n = 0x${L:$((i*2)):2}"
  done
else
  echo "ext_csd indisponivel (debugfs)"
fi

echo "--- teste de escrita"
dd if="$P" of=/root/p_original.bin bs=1M count=1 iflag=direct status=none
head -c 1048576 /dev/urandom > /tmp/pat.bin
dd if=/tmp/pat.bin of="$P" bs=1M count=1 oflag=direct conv=fsync status=none; echo "dd escrita rc=$?"
sync; echo 3 > /proc/sys/vm/drop_caches
dd if="$P" of=/tmp/rb.bin bs=1M count=1 iflag=direct status=none; echo "dd leitura rc=$?"
D1="$(cmp -l /tmp/rb.bin /tmp/pat.bin | wc -l)"
D2="$(cmp -l /tmp/rb.bin /root/p_original.bin | wc -l)"
echo "bytes diferentes do padrao gravado : $D1"
echo "bytes diferentes do conteudo antigo: $D2"
if   [ "$D1" = 0 ]; then R="ESCRITA OK"
elif [ "$D2" = 0 ]; then R="ESCRITA IGNORADA (a memoria devolve o dado antigo)"
else R="ESCRITA CORROMPIDA ($D1 bytes errados)"; fi
dd if=/root/p_original.bin of="$P" bs=1M count=1 oflag=direct conv=fsync status=none; echo "restauracao rc=$?"
echo "RESULTADO: $R"
