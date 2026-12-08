# TV Box Linux Desktop (Armbian + XFCE4 via Chroot ARM64)

Scripts de provisionamento offline e notas de engenharia reversa para transformar uma TV Box ARM64 em um desktop Linux completo e leve utilizando **Armbian (Debian 12 Bookworm)** e **XFCE4**, preparado diretamente a partir de um host **Fedora Linux x86_64** antes mesmo do primeiro boot.

---

## Stack & Versões Testadas

| Componente | Versão / Especificação | Observações |
| :--- | :--- | :--- |
| **Host de Preparação** | Fedora Linux Workstation (`x86_64`) | Emulação transparente de binários `aarch64` via `qemu-user-static` |
| **Sistema Alvo (OS)** | Armbian baseado em Debian 12.15 (`bookworm`) | Arquitetura `arm64` (`aarch64`) |
| **Ambiente Gráfico** | Xorg `1:7.7+23` + XFCE `4.18` (`xfwm4`, `xfdesktop4`, `xfce4-panel`) | Instalação enxuta com `--no-install-recommends` (~775 MB totais) |
| **Display Manager** | LightDM `1.26.0` + `lightdm-gtk-greeter` | Configurado com `autologin` direto na sessão gráfica |
| **Navegador Web** | Firefox ESR `153.8.0esr-1~deb12u1` (`arm64`) | Navegação web completa em arquitetura ARM64 |
| **Rede & Conectividade** | NetworkManager `1.42.4` + `nm-applet` | Gerenciamento gráfico de Wi-Fi e Ethernet no painel |
| **Bluetooth & Periféricos** | `bluez 5.66` + `blueman 2.3.5` | Suporte a mouse, teclado e gamepads Bluetooth |
| **Controle Remoto IR** | `ir-keytable 1.22.1` (`rc-core`) + `xdotool` | Mapeamento de sinais infravermelhos (`nec`) para eventos de teclado/mouse X11 |
| **Locale** | `pt_BR.UTF-8` | Gerado offline via `locale-gen` dentro do `chroot` |

---

## Descobertas Técnicas & Curiosidades

### 1. Provisionamento Cross-Architecture Offline (`x86_64` -> `arm64`)
Em vez de instalar pacotes na TV Box via rede lenta ou interface de terminal limitada após o boot, toda a pilha gráfica (`276 pacotes` no total) é instalada diretamente na partição `ext4` do cartão SD usando `chroot` no Fedora. O kernel do host intercepta os binários ELF `aarch64` do `apt-get` e `dpkg` via `binfmt_misc` + `qemu-aarch64-static`.

### 2. Armadilha do `/etc/resolv.conf` no Chroot do Armbian
No Armbian/Debian com `systemd-resolved`, `/etc/resolv.conf` é um **link simbólico** apontando para `/run/systemd/resolve/stub-resolv.conf`.
* **O problema:** Dentro do `chroot` (onde o `systemd-resolved` do convidado não está rodando), tentar sobrescrever `/etc/resolv.conf` via `cp -L` falha (`são o mesmo arquivo`) ou deixa o arquivo apontando para um alvo inexistente, fazendo o `apt-get` falhar com `getaddrinfo: Device or resource busy` / `Temporary failure resolving`.
* **A solução:** Apagar explicitamente o symlink (`rm -f /etc/resolv.conf`), gravar servidores DNS estáticos (`1.1.1.1` e `8.8.8.8`) durante a execução do `chroot` e restaurar o symlink original (`ln -sf /run/systemd/resolve/stub-resolv.conf /etc/resolv.conf`) antes de desmontar o cartão SD.

### 3. Automount Duplo do Desktop no Fedora
Ao plugar um cartão SD com partição `ext4` (`armbi_root`), o GNOME Files/udisks2 monta automaticamente em `/run/media/<user>/armbi_root`. Se você também montar em `/tmp/sd_linux`, ambos compartilham o mesmo dispositivo de bloco e precisam ser desmontados (`umount -lf`) antes de ejetar o cartão com segurança.

### 4. Instalação Enxuta com `--no-install-recommends`
Instalar o metapacote `xfce4` padrão puxa dezenas de pacotes pesados desnecessários para armazenamento flash/SD. Usando `--no-install-recommends` e selecionando cirurgicamente `dbus-x11`, `network-manager-gnome`, `blueman` e `firefox-esr`, o sistema mantém todas as funcionalidades essenciais (áudio PulseAudio, bandeja de rede, Bluetooth e aceleração Mesa/DRM) ocupando menos de 800 MB adicionais (70% de uso em um SD de ~3,6 GB).

### 5. Controle Remoto Original da TV Box como Teclado e Mouse
Controles infravermelhos de TV Box não são reconhecidos nativamente como mouses no X11; eles enviam *scancodes* brutos (geralmente protocolo `nec`) para o receptor IR da placa (`rc-core`).
* O utilitário `ir-keytable` intercepta esses códigos no kernel e os converte em eventos `KEY_UP`, `KEY_DOWN`, `KEY_ENTER` e `KEY_ESC`.
* Combinado ao `xdotool` vinculado aos atalhos de teclado do XFCE, as setas do controle remoto também podem mover o cursor do mouse (`xdotool mousemove_relative`) e disparar cliques (`xdotool click 1`).

---

## Como Usar

### Passo 1: Provisionar o Cartão SD no PC (Fedora)
Com o cartão SD gravado com a imagem base do Armbian e espetado no leitor (ex.: `/dev/sda1`):

    chmod +x scripts/01_provision_chroot_desktop.sh
    ./scripts/01_provision_chroot_desktop.sh /dev/sda1 take

### Passo 2: Primeiro Boot na TV Box
1. Insira o cartão SD na TV Box e ligue-a.
2. O sistema fará login automático no XFCE4 em português (`pt_BR.UTF-8`).
3. Conecte-se ao Wi-Fi pelo ícone do NetworkManager no canto superior direito ou pareie um mouse/teclado via ícone do Bluetooth (`blueman`).

### Passo 3: Mapear o Controle Infravermelho (IR)
No terminal da TV Box, descubra os códigos hexadecimais do seu controle:

    sudo ir-keytable -t

Aperte os botões direcionais, **OK** e **Voltar**, atualize os códigos hexadecimais em `scripts/02_setup_ir_remote.sh` se necessário e execute:

    ./scripts/02_setup_ir_remote.sh

---

## Visão Geral da Arquitetura & Evolução do Projeto

O objetivo deste projeto é transformar a TV Box **TX10 Pro** (placa **Allwinner H313**, identificada pelo kernel como `X96Q TV-Box LPDDR3`, usando o DTB `sun50i-h313-x96q-lpddr3.dtb` e kernel `6.12.64-current-sunxi64`) em uma estação desktop Linux funcional rodando **Armbian (Debian 12 Bookworm) + XFCE4**, superando limitações de hardware embarcado (periféricos proprietários, Wi-Fi SDIO e receptor infravermelho).

### Estrutura do Repositório

- `README.md` — Visão geral, provisionamento chroot ARM64 e guia principal
- `configs/` — Arquivos de configuração validados (`tx10pro.toml`, `99-ir-protocols.rules`, `tx10-ir-keymap.service`)
- `scripts/` — Scripts reutilizáveis de automação (`inspect_h313_dtb.sh`, `install_ir_keymap.sh`)
- `docs/` — Documentação modular por frente técnica:
  - [docs/01-hardware-e-boot.md](docs/01-hardware-e-boot.md) — Especificações reais do H313, DTB ativo e ambiente gráfico XFCE4
  - [docs/02-controle-ir-necx.md](docs/02-controle-ir-necx.md) — Engenharia reversa do receptor `sunxi-ir` e scancodes capturados (`necx`, `0x9f7xx`)
  - [docs/03-wifi-ssv6x5x-e-pendencias.md](docs/03-wifi-ssv6x5x-e-pendencias.md) — Status do módulo Wi-Fi (`5356:6031`) e próximos passos
