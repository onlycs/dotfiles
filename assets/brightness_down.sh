#!/bin/bash

if [ "$(brightnessctl get)" -eq 0 ]; then
  nix-shell -p libnotify --run 'notify-send -a "System" "Turning screen off"'
  sleep 0.25
  hyprctl dispatch 'hl.dsp.dpms({ action = "disable" })'
  exit 0
fi

brightnessctl set 5%-
