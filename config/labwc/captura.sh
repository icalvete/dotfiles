#!/bin/sh
# Capturas en labwc (github.com/icalvete/dotfiles, config/labwc)
#   captura.sh          todas las pantallas
#   captura.sh zona     una zona que se elige con el ratón (necesita slurp)
# Se guardan en ~/Pictures/Capturas, se copian al portapapeles (si hay wl-copy) y avisan.
d="$(xdg-user-dir PICTURES)/Capturas"; mkdir -p "$d"
f="$d/captura-$(date +%Y%m%d-%H%M%S).png"
if [ "${1:-}" = zona ]; then
  command -v slurp >/dev/null || { notify-send "Captura" "Falta slurp para elegir zona"; exit 1; }
  zona="$(slurp)" || exit 0
  grim -g "$zona" "$f" || exit 1
else
  grim "$f" || exit 1
fi
command -v wl-copy >/dev/null && wl-copy --type image/png < "$f"
notify-send -i "$f" "Captura guardada" "$f"
