#!/bin/sh
dir="$HOME/Pictures/Screenshots"; mkdir -p "$dir"
grim -o "$(hyprctl activeworkspace -j | jq -r '.monitor')" - | satty --filename - --output-filename "$dir/$(date +%F_%H-%M-%S).png" --copy-command wl-copy
