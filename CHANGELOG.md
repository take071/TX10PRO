# Changelog

## 2026-12-07
### Adicionado
- `scripts/lib/common.sh` — verificações de segurança (dispositivo de bloco, removível, tamanho).
- `scripts/00_flash_base_image.sh` — grava a imagem base direto no cartão (sem arquivo no PC).
- `scripts/card_run_once.sh` — roda um script dentro da box no próximo boot e salva o log no cartão.
- `scripts/03_install_ssv_wifi.sh` e `scripts/build_ssv6x5x_module.sh` — build/instalação do driver Wi-Fi SSV.
- `scripts/detect_soc_usb.sh` — identifica o SoC por USB em modo de gravação.
- `scripts/diagnostics/` — `emmc_write_test.sh`, `emmc_backup_readonly.sh`, `dump_uboot_env.sh`.
- `patches/ssv6x5x-add-sdio-id-5356-6031.patch`.
- `configs/not_logged_in_yet.example` — primeiro login do Armbian sem teclado.
- Documentação: `docs/00-indice.md`, `04` a `07`, `PENDENCIAS.md`.
- `.gitignore` (imagens, backups, segredos).

### Descoberto
- A eMMC ignora escritas (`docs/04-diagnostico-emmc.md`); o caminho viável é rodar tudo pelo cartão.
