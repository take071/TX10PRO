# Pendências

## Quando o cartão for encontrado (ou ao usar um novo)

- [ ] Se for o cartão antigo: montar a partição `ext4` e conferir `df -h` (espaço depois do XFCE).
- [ ] Se for um cartão novo: seguir `06-recriar-cartao-sd.md`.
- [ ] Refazer o backup do cabeçalho da eMMC (boot0/bootloader originais da placa):
      `scripts/diagnostics/emmc_backup_readonly.sh` via `card_run_once.sh`. A eMMC ainda é **legível**.
- [ ] Guardar esse backup **fora** do cartão (nuvem/pendrive); o único exemplar anterior ficou no cartão perdido.
- [ ] Testar o driver Wi-Fi (`07-wifi-driver-build.md`) e anexar o log `tx10-ssvlog.log` em `docs/`.

## Em aberto

- [ ] Wi-Fi: validar o `ssv6x5x` com o ID `5356:6031` (ou usar adaptador USB/cabo).
- [ ] Bluetooth: verificar qual chip atende esta placa (os serviços Unisoc ficam mascarados no teste do Wi-Fi).
- [ ] Documentar `bootloader_funcional.bin` (origem, finalidade, sha256) — ver `00-indice.md`.
- [ ] Atualizar o `README` e o `docs/01-hardware-e-boot.md` se houver menção a H616 (o SoC é H313).
- [ ] Controle de cursor via IR (`xbindkeys`/`xdotool`): validar no cartão.
- [ ] Confirmar a causa original da falha da eMMC (queda de energia?): só em bancada de eletrônica.

## Ideias

- [ ] Validar a imagem com cartão de 8 GB+ e medir tempo de boot.
- [ ] Empacotar tudo (`01`…`03`) em um único `make-card.sh` com confirmações.
