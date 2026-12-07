#!/bin/bash

killall -q hypridle

if ls /sys/class/power_supply/BAT* >/dev/null 2>&1; then
  hypridle -c "$HOME/.config/hypr/hypridle-laptop.conf" &
else
  hypridle -c "$HOME/.config/hypr/hypridle-desktop.conf" &
fi
