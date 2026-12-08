# Driver Wi-Fi `ssv6x5x` — build e instalação

## O que se sabe (fato)

- ID SDIO do chip desta placa: **`5356:6031`** (`mmc3:0001:1`); o cartão enumera no boot.
- O driver Unisoc da imagem (`sprdwl_ng` / `uwe5622_bsp_sdio`) dá timeout (`unisoc_wifi probe ... error -1`).
- Firmware já presente na imagem: `/lib/firmware/ssv6x5x-sw.bin` e `ssv6x5x-wifi.cfg`.
- Kernel da imagem: `6.12.64-current-sunxi64`, sem `MODVERSIONS` e sem assinatura de módulos;
  `vermagic = 6.12.64-current-sunxi64 SMP mod_unload aarch64`. Não há cabeçalhos do kernel no cartão.
- Existe um port do driver SSV6256P para kernel 6.12+ (`cdhigh/armbian_sv6256p`), mas a tabela de IDs
  dele só aceita `3030:3030`. Os relatos conhecidos dessa placa usam `3030:3030`.

## O que foi feito

- `patches/ssv6x5x-add-sdio-id-5356-6031.patch` acrescenta o ID `5356:6031` à tabela SDIO.
- `scripts/build_ssv6x5x_module.sh` compila no PC (cross-compile aarch64), usando o código do kernel
  6.12.64 e o `.config`; confere o `vermagic`. Testado: compila e o `vermagic` bate.
- `scripts/03_install_ssv_wifi.sh` instala no cartão, bloqueia os módulos Unisoc, mascara
  `aw859a-wifi/bluetooth.service` e agenda um log (`/root/tx10-ssvlog.log`).

## O que NÃO está confirmado

- **Não foi testado em hardware.** Não se sabe se o chip `5356:6031` fala o mesmo protocolo do SV6256P.
  Se o log mostrar `CHIP ID:` e aparecer `wlan0`, funcionou; se não reconhecer o chip, o driver não serve.
- O Bluetooth fica desativado durante o teste (serviços Unisoc mascarados).
- Relatos de outras placas citam também ajustes na árvore de dispositivo (pino de reset) e retentativas
  de sonda no boot a frio; aqui o cartão SDIO já enumera sozinho, então podem não ser necessários.

## Uso

```bash
sudo dnf install gcc-aarch64-linux-gnu make bc flex bison openssl-devel elfutils-libelf-devel git curl tar kmod
# IDEAL: usar a config real do kernel do cartão (garante o vermagic):
CONFIG_FILE=/mnt/tx10/boot/config-6.12.64-current-sunxi64 bash scripts/build_ssv6x5x_module.sh
bash scripts/03_install_ssv_wifi.sh --root /mnt/tx10 --ko out/ssv6x5x.ko
rm -rf /tmp/tx10-ssv-build      # limpar o diretório temporário
```

## Alternativas se o driver não servir

1. Cabo de rede (o Ethernet da placa é reconhecido pelo kernel).
2. Adaptador USB Wi-Fi com chip suportado nativamente (Realtek ou MediaTek comuns).
