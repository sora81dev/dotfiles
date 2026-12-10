#!/bin/sh
# Low battery toast sound on/off (read by quickshell/battery/shell.qml)
state_dir="${XDG_STATE_HOME:-$HOME/.local/state}/quickshell-battery"
mute="$state_dir/muted"

case "$1" in
  toggle)
    mkdir -p "$state_dir"
    if [ -e "$mute" ]; then rm -f "$mute"; else touch "$mute"; fi
    pkill -RTMIN+8 waybar
    ;;
  *)
    if [ -e "$mute" ]; then
      printf '{"text": "󰂛", "tooltip": "バッテリー通知音: オフ", "class": "muted"}\n'
    else
      printf '{"text": "󰂚", "tooltip": "バッテリー通知音: オン", "class": "on"}\n'
    fi
    ;;
esac
