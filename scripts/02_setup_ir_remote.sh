#!/usr/bin/env bash
set -euo pipefail

# Mapeia os scancodes infravermelhos (rc-core / ir-keytable) do controle da TV Box.
# Rode 'sudo ir-keytable -t' na TV Box antes para confirmar os códigos hexadecimais.

KEYMAP_FILE="/etc/rc_keymaps/tvbox_ir.toml"

sudo tee "$KEYMAP_FILE" > /dev/null << 'KEYMAP'
[[protocols]]
name = "tvbox_ir"
protocol = "nec"
[protocols.scancodes]
0x001a = "KEY_UP"
0x0048 = "KEY_DOWN"
0x0047 = "KEY_LEFT"
0x0007 = "KEY_RIGHT"
0x0006 = "KEY_ENTER"
0x000a = "KEY_ESC"
0x0018 = "KEY_HOMEPAGE"
0x0014 = "KEY_VOLUMEUP"
0x0010 = "KEY_VOLUMEDOWN"
KEYMAP

sudo ir-keytable -c -w "$KEYMAP_FILE"

if ! grep -q "tvbox_ir.toml" /etc/rc.local 2>/dev/null; then
  sudo sed -i '/^exit 0/i /usr/bin/ir-keytable -c -w /etc/rc_keymaps/tvbox_ir.toml' /etc/rc.local
fi

echo "Mapa IR carregado e persistido em /etc/rc.local."
