# TX10 Pro Linux Desktop — Armbian + XFCE4 via Chroot ARM64

> **Status do Projeto:** 🚧 **Em desenvolvimento ativo** — O sistema já realiza boot gráfico funcional no ambiente XFCE4 e possui captura validada do controle infravermelho (`necx`), com ajustes em andamento para otimização do tempo de boot, movimentação de cursor via IR (`xbindkeys`/`xdotool`) e validação do driver Wi-Fi SDIO (`ssv6x5x`).

Scripts de provisionamento offline, configurações validadas e notas de engenharia reversa para transformar uma TV Box **TX10 Pro** (baseada no SoC **Allwinner H313**, identificada pelo kernel como `X96Q TV-Box LPDDR3`) em um desktop Linux leve e funcional utilizando **Armbian (Debian 12 Bookworm)** e **XFCE4**, preparado diretamente a partir de um host **Fedora Linux x86_64** antes mesmo do primeiro boot.

---

## Sumário

1. [Arquitetura & Estrutura do Repositório](#arquitetura--estrutura-do-repositório)
2. [Stack & Versões Testadas](#stack--versões-testadas)
3. [Descobertas Técnicas & Engenharia Reversa](#descobertas-técnicas--engenharia-reversa)
4. [Guia de Uso (Provisionamento & Configuração)](#guia-de-uso-provisionamento--configuração)
5. [Status Atual & Roadmap](#status-atual--roadmap)

---

## Arquitetura & Estrutura do Repositório

O projeto separa a automação de build offline, os arquivos de configuração do sistema alvo e a documentação técnica modular:

```text
TX10PRO/
├── README.md                              # Visão geral, stack, descobertas técnicas e guia principal
├── configs/
│   ├── tx10pro.toml                       # Keymap validado do controle original (protocolo necx, faixa 0x9f7xx)
│   ├── 99-ir-protocols.rules              # Regra udev para carga automática do mapa IR no boot
│   └── tx10-ir-keymap.service             # Serviço systemd para persistência do keymap no dispositivo rc0
├── scripts/
│   ├── 01_provision_chroot_desktop.sh     # Provisionamento offline da pilha gráfica via chroot ARM64
│   ├── 02_setup_ir_remote.sh              # Configuração inicial do receptor IR e atalhos
│   ├── inspect_h313_dtb.sh                # Inspeção do nó IR dentro do DTB sun50i-h313-x96q-lpddr3.dtb
│   └── install_ir_keymap.sh               # Instalação automatizada das configs IR na partição armbi_root
└── docs/
    ├── 01-hardware-e-boot.md              # Especificações reais do H313, DTB ativo e ambiente gráfico XFCE4
    ├── 02-controle-ir-necx.md             # Engenharia reversa do receptor sunxi-ir e scancodes capturados
    └── 03-wifi-ssv6x5x-e-pendencias.md    # Diagnóstico do módulo Wi-Fi (5356:6031) e pendências abertas
