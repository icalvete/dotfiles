#!/bin/bash
# Enlaza en ~/.config la configuración de escritorio de este repo (labwc, waybar, swaync,
# foot, fuzzel, swaylock, btop, fastfetch), los gtk.css de GTK 3 y 4, ~/.config/autostart
# (blueman y aspecto-gnome) y las órdenes fijar y aspecto en ~/.local/bin. Solo toca eso.
#   ./link-config.sh             enlaza; si ya hay una carpeta de verdad, la aparta
#                                como <carpeta>.antes-<fecha> y no la borra
#   ./link-config.sh --uninstall quita solo los enlaces que apuntan a este repo y
#                                devuelve la última copia apartada, si la hay
set -euo pipefail

REPO="$(cd "$(dirname "$0")" && pwd)"
APPS=(labwc waybar swaync foot fuzzel swaylock btop fastfetch xdg-desktop-portal)
# Ficheros sueltos dentro de carpetas que pueden tener más cosas (se enlaza solo el fichero)
FILES=(autostart/blueman.desktop autostart/aspecto-gnome.desktop gtk-3.0/gtk.css gtk-4.0/gtk.css)
# Órdenes en ~/.local/bin: nombre y fichero del repo
BINS=("fijar:config/waybar/fijar.py" "aspecto:config/labwc/aspecto.sh")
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
  for f in "${FILES[@]}"; do
    dst="$HOME/.config/$f"
    if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$REPO/config/$f" ]; then
      rm "$dst"
      echo "quitado el enlace $dst"
      last="$(ls -d "$dst".antes-* 2>/dev/null | sort | tail -1 || true)"
      if [ -n "$last" ]; then
        mv "$last" "$dst"
        echo "devuelta la copia $last"
      fi
    fi
  done
  for b in "${BINS[@]}"; do
    dst="$HOME/.local/bin/${b%%:*}"
    if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$REPO/${b#*:}" ]; then
      rm "$dst"
      echo "quitado el enlace $dst"
    fi
  done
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

for f in "${FILES[@]}"; do
  src="$REPO/config/$f"
  dst="$HOME/.config/$f"
  mkdir -p "$(dirname "$dst")"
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

# Las órdenes «fijar» (aplicaciones fijadas en la barra) y «aspecto» (escala y letra por sesión)
mkdir -p "$HOME/.local/bin"
for b in "${BINS[@]}"; do
  dst="$HOME/.local/bin/${b%%:*}"
  if [ ! -e "$dst" ]; then
    ln -s "$REPO/${b#*:}" "$dst"
    echo "enlazado: $dst"
  fi
done
"$REPO/config/waybar/fijar.py" --regenerar || echo "aviso: no se pudo generar la barra de fijadas"
