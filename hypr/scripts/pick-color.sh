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
notify-send \
    --app-name="Sélecteur de couleur" \
    --urgency=normal \
    "Couleur copiée" \
    "$color"
