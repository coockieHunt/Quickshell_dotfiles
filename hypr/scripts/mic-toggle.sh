#!/bin/sh
wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle
if wpctl get-volume @DEFAULT_AUDIO_SOURCE@ | grep -q MUTED; then
  amixer -c 1 sset Capture nocap
else
  amixer -c 1 sset Capture cap
fi
