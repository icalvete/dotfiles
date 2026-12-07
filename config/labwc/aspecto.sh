#!/bin/bash
# Escala y letra de las aplicaciones según la sesión (github.com/icalvete/dotfiles, config/labwc).
#
# GNOME guarda en dconf un «factor de escalado de texto». Chrome, Claude Desktop y el resto de
# apps hechas con Chromium lo usan como escala de toda su interfaz y, si no es 1, redondean mal
# el tamaño de la ventana: maximizadas en labwc se pasan unos píxeles al otro monitor. En labwc
# la escala va a 1 y la letra pequeña se consigue con el tamaño de la fuente. GNOME se queda
# como estaba.
#
#   aspecto labwc   escala 1.0 y letra 9.5 (lo lanza el autostart de labwc)
#   aspecto gnome   escala 0.85 y letra 11, lo de siempre (lo lanza el autostart de GNOME)
#   aspecto antes   como estaba todo antes: lo de GNOME y sin los gtk.css de este repo
#
# Las apps ya abiertas no cambian: hay que cerrarlas y volver a abrirlas.
set -euo pipefail

FONT_FAMILY="Ubuntu Sans"
KEY=org.gnome.desktop.interface

poner() {  # $1 escala, $2 tamaño de letra
  gsettings set "$KEY" text-scaling-factor "$1"
  gsettings set "$KEY" font-name "$FONT_FAMILY $2"
  echo "escala $1, letra $FONT_FAMILY $2"
}

case "${1:-}" in
  labwc) poner 1.0 9.5 ;;
  gnome) poner 0.85 11 ;;
  antes)
    poner 0.85 11
    REPO="$(cd "$(dirname "$(readlink -f "$0")")/../.." && pwd)"
    for v in gtk-3.0 gtk-4.0; do
      f="$HOME/.config/$v/gtk.css"
      if [ -L "$f" ] && [ "$(readlink "$f")" = "$REPO/config/$v/gtk.css" ]; then
        rm "$f"
        echo "quitado $f"
      fi
    done
    echo "Cierra y vuelve a abrir las aplicaciones para verlo."
    ;;
  *)
    sed -n '2,/^set -e/p' "$0" | sed '$d; s/^# \{0,1\}//'
    exit 1
    ;;
esac
