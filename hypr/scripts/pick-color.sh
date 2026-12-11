#!/usr/bin/env bash
set -euo pipefail

color="$(hyprpicker -f hex -l -b)"

if [[ "$color" =~ ^[[:xdigit:]]{6}$ ]]; then
    color="#$color"
fi

if [[ ! "$color" =~ ^#[[:xdigit:]]{6}$ ]]; then
    printf 'hyprpicker returned an invalid hex color: %s\n' "$color" >&2
    exit 1
fi

printf '%s' "$color" | wl-copy
qs ipc call notifications colorCopied "$color"
