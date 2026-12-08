# Histórico de tentativas

| # | Tentativa | Resultado | Observação |
| :-: | :--- | :--- | :--- |
| 1 | `boot0` Allwinner H3 (32-bit) modificado (`work_mode=1`) | LED vermelho fixo, sem vídeo | Hipótese: o cartão foi lido (o comportamento mudou em relação ao loop) |
| 2 | `boot0` H313 (X96Q) com `work_mode=1` | LED vermelho | Patch de H3 corrompeu parâmetros de RAM 64-bit |
| 3 | `boot0` H313 original intacto | LED vermelho | |
| 4 | `boot0` H616 (X96 Mate Plus) original | LED vermelho | |
| 5 | Multitool RK322x (Rockchip) | Ignorado (loop do Android continua) | Esperado: o chip é Allwinner |
| 6 | **Armbian X96Q LPDDR3 (6.12.64) pelo cartão** | **Boot OK** (assistente de primeiro uso na TV) | Evidência forte: SoC Allwinner H313 |
| 7 | Serviços de diagnóstico via systemd one-shot | OK | Padrão em `scripts/card_run_once.sh` |
| 8 | Mensagem `boot-recovery`/`--wipe_data` no `misc` | Ignorada | Escrita não persiste (ver doc 04) |
| 9 | Zerar início de `UDISK`, `metadata`, `misc` | Sem mudança | Idem |
| 10 | Editar `boot_normal` no `env` (v1) | Não gravou nada | Bug do script: byte nulo inicial lido como "fim" |
| 11 | Editar `boot_normal` no `env` (v2, com CRC e releitura) | Releitura divergiu; **original restaurado** | Mais um sinal de escrita ignorada |
| 12 | Teste de escrita em `empty` | **ESCRITA IGNORADA** | Conclusão do doc 04 |
| 13 | Wi-Fi pelo driver Unisoc (`sprdwl_ng`) | Timeout na sonda | Chip é outro (SDIO `5356:6031`) |
| 14 | Compilar `ssv6x5x` para 6.12.64 + ID `5356:6031` | Compila; vermagic confere | **Sem teste em hardware** (doc 07) |

## Correção de conclusões anteriores

- Um registro antigo concluía que "toda a família Allwinner foi descartada". **Isso estava errado.**
  Hipótese forte: o `boot0` de outra placa roda, mas falha ao inicializar a RAM da placa real (parâmetros `dram_para`
  diferentes), o que também dá LED vermelho e tela sem sinal. O item 6 sustenta isso.
- O SoC é **H313** (kernel: `X96Q TV-Box LPDDR3`, DTB `sun50i-h313-x96q-lpddr3.dtb`). O
  `overlay_prefix=sun50i-h616` do Armbian é só o prefixo padrão da família.

## Lições

1. Todo script que grava um resultado final deve dar `sync` **depois** de escrever a mensagem
   final; senão o log do cartão sai cortado se a fonte for desligada logo em seguida.
2. Todo script que escreve em dispositivo confere `PARTLABEL`/tipo do dispositivo antes (nunca por número fixo).
3. Editar `env` do U-Boot exige conferir o CRC e reler o que foi escrito; restaurar se divergir.
4. Scripts destrutivos de tentativas (limpar `misc`/`UDISK`, editar `env`) **não** foram incluídos
   no repositório de propósito: não resolveram e podem causar dano em outra placa.
