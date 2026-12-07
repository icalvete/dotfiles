#!/bin/sh
# Capturas en labwc, al estilo de GNOME (github.com/icalvete/dotfiles, config/labwc)
#   captura.sh         arrastrar: recorte de una zona; clic en una pantalla: esa pantalla;
#                      Esc: cancelar (necesita slurp)
#   captura.sh todo    las dos pantallas de golpe
# Se guarda en ~/Pictures/Capturas, se copia al portapapeles (con wl-copy) y avisa qué cogió.
d="$(xdg-user-dir PICTURES)/Capturas"; mkdir -p "$d"
f="$d/captura-$(date +%Y%m%d-%H%M%S).png"

pantalla() {  # nombre legible de la pantalla que empieza en la x dada
  case "$1" in 0) echo "pantalla izquierda" ;; 1920) echo "pantalla derecha" ;; *) echo "pantalla" ;; esac
}

if [ "${1:-}" = todo ]; then
  grim "$f" || exit 1
  que="las dos pantallas"
else
  command -v slurp >/dev/null || { notify-send "Captura" "Falta slurp para recortar; con Mayús+Imprimir se capturan las dos pantallas"; exit 1; }
  # -o: las pantallas valen como recuadros ya hechos (clic = pantalla entera)
  zona="$(slurp -o -d -b 00000088 -c 10b981ff -s 10b98122 -w 2 -f '%x,%y %wx%h')" || exit 0
  grim -g "$zona" "$f" || exit 1
  x="${zona%%,*}"; tam="${zona#* }"
  if [ "$tam" = 1920x1200 ]; then que="$(pantalla "$x")"; else que="recorte de $tam"; fi
fi

if command -v wl-copy >/dev/null; then
  wl-copy --type image/png < "$f"; donde="copiada al portapapeles y guardada en Capturas"
else
  donde="guardada en Capturas"
fi
notify-send -i "$f" "Captura: $que" "$donde\n$(basename "$f")"
