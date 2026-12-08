# 02. Controle Remoto Infravermelho (IR) — Protocolo NECX

## Diagnóstico do Receptor (`sunxi-ir`)
- O DTB `sun50i-h313-x96q-lpddr3.dtb` já ativa nativamente o nó `/soc/ir@7040000` (`status = "okay"`), registrando `/dev/input/event0` e `/dev/lirc0`.
- O parâmetro `overlays=ir` foi removido de `/boot/armbianEnv.txt` para evitar conflito com o nó nativo.
- O mapa padrão do kernel (`rc-beelink-gs1`) foi substituído pelo mapa customizado `configs/tx10pro.toml`.

## Protocolo & Scancodes Validados
- **Protocolo:** `necx`
- **Faixa de códigos:** `0x9f7xx` (capturados via `ir-keytable -s rc0 -t`).
- **Arquivos no repositório:**
  - `configs/tx10pro.toml` — Tabela de mapeamento dos botões.
  - `configs/99-ir-protocols.rules` — Regra `udev` para carga automática.
  - `configs/tx10-ir-keymap.service` — Unidade `systemd` de persistência no boot.
  - `scripts/install_ir_keymap.sh` — Instalador automatizado para a partição `armbi_root`.

## Próximo Passo (Cursor do Mouse no XFCE)
- Instalar `xbindkeys` via `chroot` e vincular as teclas direcionais (`Up`, `Down`, `Left`, `Right`, `Return`) a movimentos relativos do ponteiro via `xdotool mousemove_relative` e `xdotool click 1`.
