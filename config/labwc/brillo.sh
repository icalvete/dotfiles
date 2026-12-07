#!/bin/sh
# Brillo de la pantalla del portátil en labwc (github.com/icalvete/dotfiles, config/labwc)
#   brillo.sh +   sube un 5 %
#   brillo.sh -   baja un 5 % (nunca hasta apagarla del todo)
# Lo cambia logind (SetBrightness de la sesión), que lo permite al usuario de la sesión
# sin root ni paquetes. Sin pantalla con brillo (un sobremesa) no hace nada.
dev=$(ls /sys/class/backlight 2>/dev/null | head -n 1)
[ -n "$dev" ] || exit 0
d=/sys/class/backlight/$dev
max=$(cat "$d/max_brightness")
cur=$(cat "$d/brightness")
paso=$((max * 5 / 100))
case "$1" in
  +) nuevo=$((cur + paso)) ;;
  -) nuevo=$((cur - paso)) ;;
  *) echo "uso: brillo.sh + | -" >&2; exit 2 ;;
esac
min=$((max / 100))
[ "$nuevo" -gt "$max" ] && nuevo=$max
[ "$nuevo" -lt "$min" ] && nuevo=$min
busctl call org.freedesktop.login1 /org/freedesktop/login1/session/auto \
  org.freedesktop.login1.Session SetBrightness ssu backlight "$dev" "$nuevo" || exit 1
# Un solo aviso que se va sustituyendo mientras se pulsa la tecla
notify-send -t 1000 -h string:x-canonical-private-synchronous:brillo \
  -h int:value:$((nuevo * 100 / max)) "Brillo" "$((nuevo * 100 / max)) %"
