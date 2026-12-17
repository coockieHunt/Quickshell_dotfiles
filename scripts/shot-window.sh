#!/bin/sh
dir="$HOME/Pictures/Screenshots"; mkdir -p "$dir"
g=$(hyprctl activewindow -j | jq -r '"\(.at[0]),\(.at[1]) \(.size[0])x\(.size[1])"')
[ "$g" != "null,null nullxnull" ] && grim -g "$g" - | satty --filename - --output-filename "$dir/$(date +%F_%H-%M-%S).png" --copy-command wl-copy
