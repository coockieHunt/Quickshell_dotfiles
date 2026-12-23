#!/bin/bash
set -o pipefail

mode=${1:-}
option=${2:-}
if [[ ! "$mode" =~ ^(region|window|screen)$ ]] || [[ -n "$option" && "$option" != "--satty" ]] || (( $# > 2 )); then
    echo "Usage: $0 {region|window|screen} [--satty]" >&2
    exit 2
fi

dir="$(xdg-user-dir PICTURES 2>/dev/null || echo "$HOME/Pictures")/Screenshots"
mkdir -p "$dir" || exit 1
file="$dir/capture-$(date +%Y%m%d-%H%M%S-%3N).png"

if [[ "$mode" == window && -n "$NIRI_SOCKET" ]]; then
    if [[ "$option" == --satty ]]; then
        echo "Satty n'est pas disponible pour la capture de fenêtre Niri." >&2
        exit 1
    fi
    exec niri msg action screenshot-window
fi

if [[ "$mode" != screen ]] && ! command -v slurp >/dev/null; then
    echo "slurp est introuvable." >&2
    exit 1
fi

if [[ "$option" == --satty ]]; then
    image=$(mktemp "${TMPDIR:-/tmp}/quickshell-screenshot.XXXXXXXX.png") || exit 1
    trap 'rm -f -- "$image"' EXIT
else
    image=$file
fi

case "$mode" in
    region)
        geo=$(slurp </dev/null) || exit 130
        grim -g "$geo" "$image" || exit 1
        ;;
    window)
        if [[ -n "$HYPRLAND_INSTANCE_SIGNATURE" ]]; then
            ws=$(hyprctl monitors -j | jq -c '[.[].activeWorkspace.id]') || exit 1
            boxes=$(hyprctl clients -j | jq -r --argjson ws "$ws" \
                '.[] | select(.workspace.id as $i | $ws | index($i))
                 | "\(.at[0]),\(.at[1]) \(.size[0])x\(.size[1])"') || exit 1
        elif [[ -n "$SWAYSOCK" ]]; then
            boxes=$(swaymsg -t get_tree | jq -r \
                '.. | objects | select(.pid? and .visible?) | .rect
                 | "\(.x),\(.y) \(.width)x\(.height)"') || exit 1
        else
            echo "Compositeur non pris en charge." >&2
            exit 1
        fi
        [[ -n "$boxes" ]] || { echo "Aucune fenêtre visible." >&2; exit 1; }
        geo=$(printf '%s\n' "$boxes" | slurp -r) || exit 130
        grim -g "$geo" "$image" || exit 1
        ;;
    screen)
        output=""
        if [[ -n "$NIRI_SOCKET" ]]; then
            output=$(niri msg --json focused-output | jq -er '.name') || exit 1
        elif [[ -n "$HYPRLAND_INSTANCE_SIGNATURE" ]]; then
            output=$(hyprctl monitors -j | jq -er '.[] | select(.focused) | .name') || exit 1
        elif [[ -n "$SWAYSOCK" ]]; then
            output=$(swaymsg -t get_outputs | jq -er '.[] | select(.focused) | .name') || exit 1
        fi
        if [[ -n "$output" ]]; then
            grim -o "$output" "$image" || exit 1
        else
            grim "$image" || exit 1
        fi
        ;;
esac

if [[ "$option" == --satty ]]; then
    satty --filename "$image" --output-filename "$file" --copy-command wl-copy
else
    wl-copy --type image/png < "$file" || exit 1
    notify-send -i "$file" "Capture enregistrée" "$file" 2>/dev/null || true
fi
