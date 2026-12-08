#!/usr/bin/env bash
# Compila o driver Wi-Fi ssv6x5x (iComm SV6256P / SSV6006) para o kernel do cartao,
# no PC, por cross-compile aarch64. Adiciona o ID SDIO 5356:6031 (chip desta placa).
# Usa um diretorio temporario (padrao /tmp/tx10-ssv-build) que pode ser apagado depois.
#
# Dependencias (Fedora): sudo dnf install gcc-aarch64-linux-gnu make bc flex bison \
#   openssl-devel elfutils-libelf-devel git curl tar
#
# Variaveis opcionais:
#   KVER_BASE=6.12.64          versao do kernel do cartao (uname -r sem o sufixo)
#   LOCALVER=-current-sunxi64  sufixo do kernel do cartao
#   CONFIG_FILE=/mnt/x/boot/config-6.12.64-current-sunxi64   (IDEAL: config real do cartao)
#   WORK=/tmp/tx10-ssv-build   OUT=./out   CROSS=aarch64-linux-gnu-
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib/common.sh
source "$here/lib/common.sh"

KVER_BASE="${KVER_BASE:-6.12.64}"
LOCALVER="${LOCALVER:--current-sunxi64}"
WORK="${WORK:-/tmp/tx10-ssv-build}"
OUT="${OUT:-$PWD/out}"
CROSS="${CROSS:-aarch64-linux-gnu-}"
CONFIG_FILE="${CONFIG_FILE:-}"
EXPECT="${EXPECT_VERMAGIC:-$KVER_BASE$LOCALVER SMP mod_unload aarch64}"
PATCH="$here/../patches/ssv6x5x-add-sdio-id-5356-6031.patch"
JOBS="$(nproc)"

need_cmd "${CROSS}gcc" make bc flex bison git curl tar
[ -f "$PATCH" ] || die "patch nao encontrado: $PATCH"
mkdir -p "$WORK" "$OUT"

# 1) codigo-fonte do kernel (arvore estavel no GitHub)
if [ ! -d "$WORK/src" ]; then
  info "Baixando kernel $KVER_BASE ..."
  curl -fL "https://codeload.github.com/gregkh/linux/tar.gz/refs/tags/v$KVER_BASE" -o "$WORK/kernel.tgz"
  mkdir -p "$WORK/src" && tar xzf "$WORK/kernel.tgz" -C "$WORK/src" --strip-components=1
  rm -f "$WORK/kernel.tgz"
fi
cd "$WORK/src"
KMAKE=(make ARCH=arm64 "CROSS_COMPILE=$CROSS")

# 2) configuracao
if [ -n "$CONFIG_FILE" ]; then
  [ -f "$CONFIG_FILE" ] || die "CONFIG_FILE nao existe: $CONFIG_FILE"
  cp "$CONFIG_FILE" .config
else
  info "CONFIG_FILE nao informado: usando defconfig ajustado (menos confiavel que a config real do cartao)"
  "${KMAKE[@]}" defconfig >/dev/null
  scripts/config --disable MODVERSIONS --disable MODULE_SIG --enable MODULES \
    --module MAC80211 --module CFG80211 \
    --disable PREEMPT_DYNAMIC --disable PREEMPT_VOLUNTARY --disable PREEMPT --enable PREEMPT_NONE \
    --set-str LOCALVERSION ""
fi
echo "$LOCALVER" > localversion
"${KMAKE[@]}" olddefconfig >/dev/null
"${KMAKE[@]}" -j"$JOBS" modules_prepare >/dev/null
info "kernelrelease da arvore: $("${KMAKE[@]}" -s kernelrelease)"

# 3) driver + patch do ID SDIO
cd "$WORK"
rm -rf drv
git clone -q --depth 1 https://github.com/cdhigh/armbian_sv6256p.git drv
cd drv
git apply --check "$PATCH" && git apply "$PATCH"
chmod +x parser-conf.sh 2>/dev/null || true
# Avisos de "simbolo nao resolvido" sao ESPERADOS (a arvore so tem modules_prepare);
# o kernel do cartao resolve esses simbolos na hora de carregar o modulo.
make ARCH=arm64 "CROSS_COMPILE=$CROSS" KSRC="$WORK/src" KBUILD_MODPOST_WARN=1 -j"$JOBS" >/dev/null \
  2> >(grep -vE 'modpost|Module.symvers|unresolved|KBUILD_MODPOST_WARN|You may get|if you want to proceed|Modules may not' >&2)
"${CROSS}strip" --strip-debug ssv6x5x.ko

# 4) conferencia do vermagic e dos IDs
VM="$(grep -a -o 'vermagic=[^[:cntrl:]]*' ssv6x5x.ko | head -1 | cut -d= -f2-)"
info "vermagic do modulo : $VM"
info "vermagic esperado  : $EXPECT"
if [ "$VM" != "$EXPECT" ]; then
  echo "AVISO: vermagic diferente. O kernel do cartao vai RECUSAR este modulo." >&2
  echo "       Passe CONFIG_FILE=<config real do cartao> ou ajuste EXPECT_VERMAGIC." >&2
fi
grep -a -o 'alias=sdio:[^[:cntrl:]]*' ssv6x5x.ko | sort -u

cp ssv6x5x.ko "$OUT/ssv6x5x.ko"
( cd "$OUT" && sha256sum ssv6x5x.ko | tee ssv6x5x.ko.sha256 )
info "Pronto: $OUT/ssv6x5x.ko   (apague $WORK quando terminar: rm -rf $WORK)"
