#!/bin/bash
# Enlaza en ~/.config la configuración de escritorio de este repo (sway, waybar, foot,
# fuzzel, mako, swaylock, btop, fastfetch). Solo toca esas carpetas.
#   ./link-config.sh             enlaza; si ya hay una carpeta de verdad, la aparta
#                                como <carpeta>.antes-<fecha> y no la borra
#   ./link-config.sh --uninstall quita solo los enlaces que apuntan a este repo y
#                                devuelve la última copia apartada, si la hay
set -euo pipefail

REPO="$(cd "$(dirname "$0")" && pwd)"
APPS=(sway waybar foot fuzzel mako swaylock btop fastfetch)
DATE="$(date +%Y%m%d%H%M%S)"
mkdir -p "$HOME/.config"

if [ "${1:-}" = "--uninstall" ]; then
  for app in "${APPS[@]}"; do
    dst="$HOME/.config/$app"
    if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$REPO/config/$app" ]; then
      rm "$dst"
      echo "quitado el enlace $dst"
      last="$(ls -d "$dst".antes-* 2>/dev/null | sort | tail -1 || true)"
      if [ -n "$last" ]; then
        mv "$last" "$dst"
        echo "devuelta la copia $last"
      fi
    fi
  done
  if [ -L "$HOME/.local/bin/fijar" ] && [ "$(readlink "$HOME/.local/bin/fijar")" = "$REPO/config/waybar/fijar.py" ]; then
    rm "$HOME/.local/bin/fijar"
    echo "quitado el enlace $HOME/.local/bin/fijar"
  fi
  exit 0
fi

for app in "${APPS[@]}"; do
  src="$REPO/config/$app"
  dst="$HOME/.config/$app"
  if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$src" ]; then
    echo "ya enlazado: $dst"
    continue
  fi
  if [ -e "$dst" ] || [ -L "$dst" ]; then
    mv "$dst" "$dst.antes-$DATE"
    echo "apartado: $dst -> $dst.antes-$DATE"
  fi
  ln -s "$src" "$dst"
  echo "enlazado: $dst -> $src"
done

# El comando «fijar» (aplicaciones fijadas en la barra) y la barra con sus iconos
mkdir -p "$HOME/.local/bin"
if [ ! -e "$HOME/.local/bin/fijar" ]; then
  ln -s "$REPO/config/waybar/fijar.py" "$HOME/.local/bin/fijar"
  echo "enlazado: $HOME/.local/bin/fijar"
fi
"$REPO/config/waybar/fijar.py" --regenerar || echo "aviso: no se pudo generar la barra de fijadas"
