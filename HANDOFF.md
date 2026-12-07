# Projeto TX10 Pro Linux Desktop — Handoff Técnico & Estado Atual

Este documento descreve toda a arquitetura, engenharia reversa, pacotes instalados, alterações de kernel/boot e pendências técnicas do projeto de conversão da TV Box **TX10 Pro** em um desktop Linux funcional (**Armbian + XFCE4**). Ele foi redigido para servir como contexto completo para continuidade técnica por outra IA ou desenvolvedor.

---

## 1. Especificações de Hardware & Ambiente

| Camada | Detalhe / Identificação |
| :--- | :--- |
| **Dispositivo Alvo** | TV Box **TX10 Pro** |
| **SoC / Arquitetura** | **Allwinner H616** (`arm64` / `aarch64`) — `overlay_prefix=sun50i-h616` |
| **Mídia de Boot** | Cartão SD (`armbi_root`, UUID `cea63b68-fba8-446f-99f2-ae2d210376ec`, partição `ext4`) |
| **Sistema Operacional** | Armbian baseado em **Debian 12.15 (`bookworm`)** |
| **Host de Desenvolvimento** | Fedora Linux Workstation (`x86_64`) via `chroot` + `qemu-user-static` (`binfmt_misc`) |
| **Usuário Configurado** | `take` (com autologin ativo no LightDM) |

---

## 2. O Que Já Foi Feito e Alterado (Concluído)

### A. Provisionamento Offline via Chroot (`x86_64` -> `arm64`)
Toda a pilha gráfica e utilitários foram instalados diretamente na partição `ext4` do cartão SD antes do boot utilizando `chroot` com emulação transparente QEMU, superando a armadilha do symlink `/etc/resolv.conf -> /run/systemd/resolve/stub-resolv.conf` (removido temporariamente para injeção de DNS `1.1.1.1`/`8.8.8.8` e restaurado antes da desmontagem).

* **Ambiente Gráfico (enxuto via `--no-install-recommends`):**
  * `xorg` (`1:7.7+23`), `xfce4` (`4.18`), `xfwm4`, `xfdesktop4`, `xfce4-panel`, `xfce4-terminal`, `dbus-x11`
  * `lightdm` (`1.26.0`) + `lightdm-gtk-greeter`
* **Navegador & Rede:**
  * `firefox-esr` (`153.8.0esr-1~deb12u1` `arm64`)
  * `network-manager` (`1.42.4`) + `network-manager-gnome` (`nm-applet`)
* **Bluetooth & Periféricos:**
  * `bluez` (`5.66`), `blueman` (`2.3.5`), `bluez-obexd` (serviço `bluetooth.service` habilitado via `systemctl enable bluetooth`)
* **Ferramentas de Entrada & Diagnóstico:**
  * `ir-keytable` (`1.22.1`), `xdotool`, `evtest`, `input-utils`
* **Localização:**
  * `locales` instalado e configurado como padrão do sistema para `pt_BR.UTF-8` (`locale-gen` + `update-locale`).

### B. Configurações de Sistema & Boot Gravadas no Cartão SD
1. **Autologin no LightDM (`/etc/lightdm/lightdm.conf.d/50-autologin.conf`):**
   ```ini
   [Seat:*]
   autologin-user=take
   autologin-user-timeout=0