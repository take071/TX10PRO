# 01. Hardware Real, DTB e Boot Gráfico (Armbian + XFCE4)

## Identificação da Placa
- **Dispositivo:** TV Box TX10 Pro (identificada pelo kernel como `X96Q TV-Box LPDDR3`)
- **SoC / Arquitetura:** Allwinner H313 (`arm64` / `aarch64`)
- **DTB Ativo:** `sun50i-h313-x96q-lpddr3.dtb`
- **Nota sobre `armbianEnv.txt`:** O parâmetro `overlay_prefix=sun50i-h616` é usado apenas como prefixo padrão da família `sunxi64` no Armbian; não aplicar overlays específicos de H616 que conflitem com o pinout do H313.
- **Kernel:** `6.12.64-current-sunxi64` (`SMP mod_unload aarch64`)

## Provisionamento Offline (Chroot ARM64)
- Ambiente gráfico enxuto (`--no-install-recommends`): `xorg`, `xfce4`, `lightdm`, `lightdm-gtk-greeter`.
- Rede, navegador e utilitários: `firefox-esr`, `network-manager`, `network-manager-gnome`, `bluez`, `blueman`, `ir-keytable`, `xdotool`, `evtest`, `input-utils`, `device-tree-compiler`.
- Localização: `pt_BR.UTF-8` e autologin configurado para o usuário `take` em `/etc/lightdm/lightdm.conf.d/50-autologin.conf`.
- Armazenamento: Cartão microSD `armbi_root` (UUID `cea63b68-fba8-446f-99f2-ae2d210376ec`, 3,5 GB total, ~895 MB livres).
