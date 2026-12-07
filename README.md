# Recuperação e Diagnóstico — TV Box "TX10 Pro" (Allwinner H313)

Registro técnico completo do diagnóstico de hardware, engenharia reversa de bootloaders Allwinner e identificação do sistema funcional via cartão SD realizado no Fedora Linux.

---

## 1. Diagnóstico de Hardware Confirmado

* **Carcaça:** TX10 Pro (modelo genérico multi-revisão).
* **Arquitetura / SoC:** **Allwinner H313** (`sunxi64` / ARMv8 64-bit) — Revisão de placa **`WFTECH_V2.0`** (compatível com `X96Q v1.3`).
* **Causa da Falha Original (Bootloop no Android):**
  * Queda e retorno abrupto de energia durante operação de escrita na memória flash interna (`eMMC`/`NAND`).
  * Como memórias flash de TV Box não possuem capacitores de proteção contra perda de energia (*Power-Loss Protection*), a interrupção corrompeu blocos críticos do sistema de arquivos e acionou a trava de proteção somente leitura (*Read-Only Lock*) do controlador interno.
  * O barramento externo do leitor de cartão SD (`MMC0`) permaneceu intacto, permitindo executar um sistema operacional completo diretamente pelo cartão sem depender da memória interna danificada.

---

## 2. Descoberta Principal: Bootloader Funcional vs. Imagens Proprietárias

Ao inspecionar o cartão microSD funcional (`3,71 GiB` / `/dev/sda`) via `dd` e `fdisk`, constatamos:

1. **Assinatura de Boot:** `eGON.BT0` com U-Boot Mainline (Armbian) gravado nos primeiros setores antes do offset `8192` (`4 MiB`).
2. **Tabela de Partições:** MBR (`dos`) com partição única `/dev/sda1` (`3,5 GiB`, tipo `83 Linux` / `ext4`) iniciando no setor `8192`.
3. **Sistema Operacional Funcional no Cartão:**
   * **Distribuição:** Debian GNU/Linux 12 (`bookworm`) — `Armbian-unofficial 26.02.0-trunk`
   * **Kernel:** `6.12.64-current-sunxi64` (`aarch64`)
   * **Device Tree:** `dtb-6.12.64-current-sunxi64/allwinner/`
4. **Backup Preso em Repositório:** Os primeiros `16 MiB` do cartão (`bootloader_funcional.bin`, contendo MBR, `boot0` e `U-Boot` compatíveis com a RAM da placa) foram extraídos diretamente via `/tmp` e enviados para este repositório.

---

## 3. Histórico de Testes e Por Que os Anteriores Falharam

| Tentativa | Abordagem / Firmware Testada | Motivo da Falha / Resultado |
| :--- | :--- | :--- |
| **1. Allwinner H3 (32-bit)** | ROM `dolphin-p1` (801 MB) extraída via `unpack_aw.py` + `fix_boot0.py` (`work_mode=1` no byte `0x28`). | **LED vermelho:** Arquitetura incompatível (32-bit ARMv7 vs 64-bit ARMv8). |
| **2. Allwinner H313 (64-bit patched)** | ROM `X96Q` (1,7 GB) com `boot0_sdcard.fex` (64 KB) modificado pelo script `fix_boot0.py` de 32-bit. | **LED vermelho:** O deslocamento `0x28` no cabeçalho `eGON.BT0` de 64 bits pertence aos parâmetros de DRAM (`dram_para`), corrompendo a inicialização da RAM. |
| **3. Allwinner H313 (64-bit intacto)** | ROM `X96Q` (1,7 GB) com `boot0_sdcard.fex` original sem modificações. | **LED vermelho:** Parâmetros de clock/timings de memória do bootloader proprietário da X96Q divergem da revisão `WFTECH_V2.0`. |
| **4. Allwinner H616 (64-bit)** | ROM `X96 Mate Plus` (1,8 GB) com `boot0_sdcard.fex` (48 KB) original. | **LED vermelho:** SoC distinto (`H616` vs `H313`). |
| **5. Armbian `sunxi64` (Atual)** | Debian 12 Bookworm (`6.12.64-current-sunxi64`) gravado no cartão SD com U-Boot Mainline. | **Sucesso:** Boot validado pela BootROM, inicialização completa da RAM e vídeo funcional pelo cartão SD. |

---

## 4. Incidentes de Ambiente Resolvidos Durante o Processo

* **Desconexão intermitente do leitor USB SD:** Quando o adaptador USB desconectava antes de comandos `dd` ou `mount`, o kernel criava arquivos regulares comuns em `/dev/sda` ou gravava no diretório local `/tmp/sd_recovery`. Resolvido com limpeza de arquivos regulares e validação obrigatória de dispositivo de bloco (`[ -b "$DEV" ]`).
* **Parser `IMAGEWTY v0x300` (`unpack_aw.py`):** Ajustados os offsets de leitura da tabela de entradas de 1024 bytes (`nome` em `0x24`, `tamanho` em `0x124`, `offset` em `0x134`).
* **Preservação do SSD local:** Todo o dump do bootloader funcional foi executado em memória temporária (`/tmp/tvbox_git`), enviado via `git push` e removido imediatamente após o upload.

---

## 5. Próximos Passos (Sistema Completo no Cartão SD)

Como o Debian 12 (`Armbian`) já está dando boot nesse cartão sem depender da memória interna da TV Box:
1. Verificar o `.dtb` ativo em `/boot/armbianEnv.txt` e o espaço livre em `/dev/sda1`.
2. Configurar rede (Wi-Fi/Ethernet) e instalar uma interface gráfica ultraleve (como **XFCE** ou **LXQt** + navegador/Kodi) ou configurar emuladores (**RetroArch**) diretamente no sistema Debian do cartão.
