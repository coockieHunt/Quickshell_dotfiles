#!/bin/sh
if command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown; then
    exit 0
fi
hyprctl dispatch 'hl.dsp.exit()'
