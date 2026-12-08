# Diagnóstico da memória interna (eMMC)

Dados coletados com o Armbian rodando pelo cartão, usando os scripts de
`scripts/diagnostics/` (todos de leitura, exceto o teste de escrita, que restaura o que altera).

## Identificação (fato)

| Campo | Valor |
| :--- | :--- |
| Modelo da memória (`name`) | `F722MB` — 7,28 GiB, DDR MMC |
| `manfid` / `oemid` / `date` / `rev` | `0x000015` / `0x0100` / 08/2022 / `0x7` |
| `pre_eol_info` (EXT_CSD 267) | `0x03` (**urgente**: reserva de blocos de reposição esgotada, pelo padrão eMMC) |
| `life_time` A/B (EXT_CSD 268/269) | `0x01` / `0x01` (0–10 % de desgaste estimado) |
| `USER_WP` / `BOOT_WP` / `BOOT_WP_STATUS` | `0x00` / `0x00` / `0x00` (nenhuma proteção de escrita ativa) |
| Flags `ro` do kernel | todas `0` |

Os campos `life_time` e `pre_eol_info` não concordam entre si; em eMMCs baratas esses
indicadores costumam ser pouco confiáveis. O `pre_eol_info = 0x03` é o mais preocupante.

## Tabela de partições GPT (fato)

`bootloader` 32M (vfat) · `env` 16M · `boot` 32M · `super` 2G · `misc` 16M · `recovery` 32M ·
`cache` 890M (ext4) · `vbmeta` 16M · `vbmeta_system` 16M · `vbmeta_vendor` 16M · `metadata` 16M (ext4) ·
`private` 16M · `frp` 512K · `empty` 15,5M · `media_data` 16M · `Reserve0` 16M (vfat) · `UDISK` 4,1G (f2fs).

- `boot` e `recovery` começam com o cabeçalho `ANDROID!` (íntegros).
- `super` tem a assinatura de metadados do Android (partições dinâmicas) no offset 4096.
- `misc` está **todo zerado** (nenhum comando de "ir ao recovery" pendente).
- `cache/recovery/last_log` mostra uma formatação de dados anterior concluída com sucesso.
- Em `UDISK`, a pasta `/data/system` não pôde ser lida (`Structure needs cleaning`).

## Variáveis do U-Boot (partição `env`) (fato)

- Formato: CRC32 (4 bytes, little-endian) + dados; o CRC cobre os bytes 4..N-1 e os dados
  **começam com um byte nulo**. Tamanho: 131072 bytes (CRC validado).
- `bootcmd=run setargs_nand boot_normal`
- `boot_normal=sunxi_flash read 45000000 boot;bootm 45000000`
- `boot_recovery=sunxi_flash read 45000000 recovery;bootm 45000000`
- `bootdelay=0`

## Teste de escrita (fato)

Escreveu-se 1 MB aleatório na partição `empty` (O_DIRECT + fsync), leu-se de volta sem cache e comparou-se:

- `dd` de escrita e de leitura terminaram com código 0 (sem erro).
- **1.044.419 bytes diferentes do padrão gravado; 0 bytes diferentes do conteúdo antigo.**
- Resultado: `ESCRITA IGNORADA` — a memória aceita o comando e devolve o dado antigo.

## Conclusão

**Hipótese forte:** a eMMC está efetivamente somente-leitura (comportamento comum em eMMCs ao
esgotar a reserva de blocos, compatível com `pre_eol_info = 0x03`). Isso explica por que
limpar dados, editar o `misc` e editar o `env` não surtiram efeito, e por que o Android fica
em loop (não consegue gravar em `/data`). Não há trava de software a remover.

**Consequência prática:** o Android original não volta por software. O caminho viável é rodar o
Linux **inteiro pelo cartão SD** (a BootROM do Allwinner lê o cartão antes da eMMC).

**Ainda não confirmado:** a causa original (README cita queda de energia). Só bancada de
eletrônica confirmaria o estado do chip.
