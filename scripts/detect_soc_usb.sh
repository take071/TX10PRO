#!/usr/bin/env bash
# Identifica o fabricante do SoC de uma TV Box ligada ao PC por cabo USB A-A em modo
# de gravacao (maskrom/burn/FEL). So le; nao grava nada.
# Rockchip 2207:xxxx | Amlogic 1b8e:xxxx | Allwinner (FEL) 1f3a:efe8
set -u
found=0
while read -r l; do
  id="$(grep -oE 'ID [0-9a-f]{4}:[0-9a-f]{4}' <<<"$l" | cut -d' ' -f2)"
  vid="${id%%:*}"; pid="${id##*:}"
  case "$vid" in
    2207) found=1; echo "$l"
          case "$pid" in
            320b) echo "  -> Rockchip RK3229/RK322x (provavel)";;
            320c) echo "  -> Rockchip RK3328/RK3318 (provavel)";;
            *)    echo "  -> Rockchip (familia a confirmar)";;
          esac;;
    1b8e) found=1; echo "$l"
          case "$pid" in
            c003) echo "  -> Amlogic GXL/GXBB (S905W/S905X)";;
            c004) echo "  -> Amlogic G12/SM1";;
            *)    echo "  -> Amlogic (familia a confirmar)";;
          esac;;
    1f3a) found=1; echo "$l"; echo "  -> Allwinner em modo FEL (sunxi-fel)";;
  esac
done < <(lsusb)
[ "$found" = 1 ] || echo "Nenhum SoC de TV Box na USB. Coloque a box em modo de gravacao e rode de novo."
