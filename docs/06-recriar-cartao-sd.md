# Recriar o cartão SD do zero

Use isto se o cartão for perdido/danificado ou ao trocar por um novo.

## Requisitos

- Cartão microSD **de 8 GB ou mais**, de marca conhecida (o de 3,7 GB ficou apertado e some o espaço do XFCE).
- PC Linux (Fedora) com internet. Nada precisa ficar no PC: a imagem vai direto para o cartão.
- A TV Box só liga pelo cartão (a eMMC interna não grava; ver `04-diagnostico-emmc.md`).
- Wi-Fi interno **não funciona** na imagem padrão (ver doc 07). Sem cabo de rede, a box fica
  sem rede até o driver SSV ser validado ou até usar um adaptador USB Wi-Fi.

## Passo a passo

1. **Gravar a imagem base** (apaga o cartão):
   ```bash
   cd ~/TX10PRO
   lsblk -o NAME,SIZE,MODEL,TRAN,RM          # identifique o cartão (RM=1)
   bash scripts/00_flash_base_image.sh --dev /dev/sdX
   ```
2. **Primeiro login sem teclado:** monte a partição `ext4` do cartão e copie
   `configs/not_logged_in_yet.example` para `/root/.not_logged_in_yet`, trocando as senhas.
   (Nunca versione o arquivo com senhas reais.)
3. **Provisionar o desktop offline** (chroot ARM64 no Fedora):
   `scripts/01_provision_chroot_desktop.sh` — veja o cabeçalho do script para os argumentos.
4. **Controle remoto IR:** `scripts/install_ir_keymap.sh` e `scripts/02_setup_ir_remote.sh`.
5. **Boot rápido:** `scripts/optimize_boot.sh`.
6. **Wi-Fi (experimental):** compile e instale o driver (doc 07):
   ```bash
   bash scripts/build_ssv6x5x_module.sh
   bash scripts/03_install_ssv_wifi.sh --root /mnt/tx10 --ko out/ssv6x5x.ko
   ```
7. Ligue a box com o cartão, a HDMI e (se tiver) o cabo de rede.

## Tarefas de diagnóstico no cartão (padrão do projeto)

Para rodar qualquer script **dentro da box**, sem teclado, e ler o resultado depois no PC:

```bash
sudo mount /dev/sdX1 /mnt/tx10
bash scripts/card_run_once.sh --root /mnt/tx10 --script scripts/diagnostics/emmc_write_test.sh --name emmctest
sudo umount /mnt/tx10
# ligue a box, espere o aviso na TV, desligue, remonte o cartão e leia:
sudo cat /mnt/tx10/root/tx10-emmctest.log
```
