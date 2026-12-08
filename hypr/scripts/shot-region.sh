#!/bin/sh
dir="$HOME/Pictures/Screenshots"; mkdir -p "$dir"
g=$(slurp) || exit
grim -g "$g" - | satty --filename - --output-filename "$dir/$(date +%F_%H-%M-%S).png" --copy-command wl-copy
