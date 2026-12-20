#!/usr/bin/env bash

pkill -x hypridle || true

if ls /sys/class/power_supply/BAT* >/dev/null 2>&1; then
  exec hypridle -c "$HOME/.config/hypr/hypridle-laptop.conf" &
else
  exec hypridle -c "$HOME/.config/hypr/hypridle-desktop.conf" &
fi
