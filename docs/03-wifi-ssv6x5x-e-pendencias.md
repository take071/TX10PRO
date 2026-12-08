# 03. Módulo Wi-Fi (SSV6x5x) & Pendências Atuais

## Estado do Driver Wi-Fi (`ssv6x5x.ko`)
- **Chip SDIO identificado:** iComm-semi `5356:6031` no barramento `mmc3`.
- **Módulo:** `ssv6x5x.ko` compilado para `6.12.64-current-sunxi64` com ID `5356:6031` adicionado e instalado em `/lib/modules/6.12.64-current-sunxi64/extra/`.
- **Bloqueios aplicados para teste:** Drivers Unisoc (`sprdwl_ng`, `uwe5622_bsp_sdio`, `sprdbt_tty`) bloqueados em `/etc/modprobe.d/tx10-nouwe.conf` e serviços `aw859a-wifi.service` / `aw859a-bluetooth.service` mascarados.
- **Sintoma observado no boot:** A inicialização demora ~2 minutos parada na etapa de rede/WLAN, indicando provável timeout do módulo `ssv6x5x` ou espera de rede online (`NetworkManager-wait-online.service`).

## Checklist para Quando o Cartão microSD For Localizado
1. **Ler o log de diagnóstico:** Montar `armbi_root` e ler `/root/ssv_log.txt` para confirmar se `wlan0` e `CHIP ID` subiram ou falharam.
2. **Destravar o boot (~20s):** Remover `/etc/modules-load.d/ssv6x5x.conf` (caso tenha dado timeout), mascarar `NetworkManager-wait-online.service` e definir `DefaultTimeoutStartSec=10s` em `/etc/systemd/system.conf.d/10-fast-boot.conf`.
3. **Finalizar controle e rede:** Instalar `xbindkeys` + `xdotool` para mover o mouse pelo controle IR e, se o Wi-Fi interno não estabilizar, usar adaptador USB Wi-Fi ou cabo Ethernet.
