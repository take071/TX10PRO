# TX10 Pro Linux Desktop — Recuperação & Armbian + XFCE4 via Chroot ARM64

> **Status do Projeto:** 🚧 **Em desenvolvimento ativo** — Sistema de recuperação via microSD funcional com boot gráfico **XFCE4** e mapeamento validado do controle remoto infravermelho (`necx`). Ajustes finais em andamento para otimização de boot (`systemd`/WLAN), controle de cursor via IR (`xbindkeys`/`xdotool`) e validação do driver Wi-Fi SDIO (`ssv6x5x.ko`).

Scripts de provisionamento offline, configurações validadas e notas de engenharia reversa para resgatar uma TV Box **TX10 Pro** (SoC **Allwinner H313**, identificada pelo kernel como `X96Q TV-Box LPDDR3`) após corrupção do firmware interno, transformando-a em um desktop Linux completo e leve utilizando **Armbian (Debian 12 Bookworm)** e **XFCE4**, preparado diretamente a partir de um host **Fedora Linux x86_64**.

---

## O Problema & A Origem do Projeto

Este projeto nasceu de um incidente crítico de hardware e software: após uma **queda brusca de energia** durante o uso da TV Box **TX10 Pro**, a interrupção repentina da alimentação corrompeu as partições do armazenamento flash interno (NAND/eMMC), deixando o aparelho preso em um **bootloop infinito** na tela inicial, sem acesso ao Android nem ao modo de recuperação (*recovery*).

Em vez de descartar o hardware ou tentar regravar imagens proprietárias antigas e instáveis do Android via cabos USB macho-macho em ferramentas fechadas, a solução adotada foi **contornar completamente o armazenamento interno corrompido**, utilizando a prioridade de boot pelo leitor de cartão **microSD** do SoC Allwinner H313 para transformar a placa em um **mini-PC desktop Linux funcional**.

---

## A Ideia & Arquitetura da Solução

A proposta é entregar um ambiente de desktop real — com navegador web completo, suporte a Bluetooth, gerenciamento de rede e controle remoto funcional — rodando de forma leve em apenas **1 GB / 2 GB de RAM** e armazenamento flash limitado:

1. **Boot Externo Autônomo:** Inicializar o kernel Linux (`6.12.64-current-sunxi64`) e o sistema raiz (`ext4`) diretamente a partir de um cartão microSD (`armbi_root`), isolando a NAND interna danificada.
2. **Provisionamento Offline Cross-Architecture (`x86_64` → `arm64`):** Como a placa ainda não possuía interface gráfica nem Wi-Fi configurado no primeiro boot, toda a pilha de desktop (**276 pacotes**) foi instalada e configurada offline no notebook **Fedora Linux** via `chroot` + emulação transparente `qemu-user-static` (`binfmt_misc`) antes mesmo de inserir o cartão na TV Box.
3. **Engenharia Reversa de Periféricos Proprietários:** Mapear o receptor infravermelho nativo da placa (`sunxi-ir`) e o chip Wi-Fi SDIO (`5356:6031`) para que o controle remoto original da TV Box opere como teclado e ponteiro de mouse no X11.

---

## Estrutura do Repositório

```text
TX10PRO/
├── README.md                              # Visão geral, história da recuperação, hardware e guia de uso
├── LICENSE                                # Licença MIT (scripts, keymaps e automações originais)
├── configs/
│   ├── tx10pro.toml                       # Keymap IR validado do controle original (protocolo necx, faixa 0x9f7xx)
│   ├── 99-ir-protocols.rules              # Regra udev para carga automática do mapa IR no boot
│   ├── tx10-ir-keymap.service             # Serviço systemd para persistência do keymap no dispositivo rc0
│   ├── xbindkeysrc                        # Atalhos X11 que convertem setas/OK em movimento de mouse e clique
│   ├── xbindkeys.desktop                  # Inicialização automática do xbindkeys na sessão XFCE4
│   └── tx10-nouwe.conf                    # Blacklist de módulos Unisoc conflitantes para testes do Wi-Fi SSV6x5x
├── scripts/
│   ├── 01_provision_chroot_desktop.sh     # Provisionamento offline da pilha gráfica via chroot ARM64
│   ├── 02_setup_ir_remote.sh              # Configuração do controle de cursor via IR (xbindkeys + xdotool)
│   ├── inspect_h313_dtb.sh                # Decompilação e inspeção do nó IR no DTB sun50i-h313-x96q-lpddr3.dtb
│   ├── install_ir_keymap.sh               # Instalação automatizada das configs IR na partição armbi_root
│   ├── tx10-mouse.sh                      # Script de movimentação relativa do ponteiro e cliques via xdotool
│   └── optimize_boot.sh                   # Remoção de timeouts de rede/firstrun para boot rápido (~20s)
└── docs/
    ├── 01-hardware-e-boot.md              # Especificações reais do Allwinner H313, DTB ativo e stack XFCE4
    ├── 02-controle-ir-necx.md             # Engenharia reversa do receptor sunxi-ir e scancodes capturados
    └── 03-wifi-ssv6x5x-e-pendencias.md    # Diagnóstico do chip Wi-Fi SDIO (5356:6031) e pendências abertas

## Documentação adicional

- Índice completo: [docs/00-indice.md](docs/00-indice.md)
- Diagnóstico da memória interna (eMMC): [docs/04-diagnostico-emmc.md](docs/04-diagnostico-emmc.md)
- Histórico de tentativas: [docs/05-historico-tentativas.md](docs/05-historico-tentativas.md)
- Recriar o cartão SD: [docs/06-recriar-cartao-sd.md](docs/06-recriar-cartao-sd.md)
- Driver Wi-Fi `ssv6x5x`: [docs/07-wifi-driver-build.md](docs/07-wifi-driver-build.md)
- Pendências: [docs/PENDENCIAS.md](docs/PENDENCIAS.md)
- Registro de mudanças: [CHANGELOG.md](CHANGELOG.md)

> Nota: a memória interna (eMMC) desta unidade ignora escritas; o sistema roda inteiro pelo cartão SD.
