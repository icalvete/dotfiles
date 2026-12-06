#!/bin/sh
# Interruptores del panel de ajustes rápidos de swaync (github.com/icalvete/dotfiles, config/swaync)
#   interruptor.sh <wifi|bluetooth|vpn> estado     -> true / false
#   interruptor.sh <wifi|bluetooth|vpn> poner      -> según $SWAYNC_TOGGLE_STATE (lo pone swaync)
VPN=fluzo-icalvete
que=$1; accion=$2
case "$que:$accion" in
  wifi:estado)      [ "$(nmcli radio wifi)" = enabled ] && echo true || echo false ;;
  wifi:poner)       [ "$SWAYNC_TOGGLE_STATE" = true ] && nmcli radio wifi on || nmcli radio wifi off ;;
  bluetooth:estado) bluetoothctl show | grep -q 'Powered: yes' && echo true || echo false ;;
  bluetooth:poner)  [ "$SWAYNC_TOGGLE_STATE" = true ] && bluetoothctl power on || bluetoothctl power off ;;
  vpn:estado)       nmcli -t -f NAME connection show --active | grep -qx "$VPN" && echo true || echo false ;;
  vpn:poner)        [ "$SWAYNC_TOGGLE_STATE" = true ] && nmcli connection up "$VPN" || nmcli connection down "$VPN" ;;
  *) echo "uso: $0 <wifi|bluetooth|vpn> <estado|poner>" >&2; exit 2 ;;
esac
