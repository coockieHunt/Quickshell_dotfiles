#!/bin/bash
set -o pipefail

mode=${1:-}
option=${2:-}
if [[ ! "$mode" =~ ^(region|window|screen)$ ]] || [[ -n "$option" && "$option" != "--satty" ]] || (( $# > 2 )); then
    echo "Usage: $0 {region|window|screen} [--satty]" >&2
    exit 2
fi

if [[ -v QUICKSHELL_SCREENSHOT_DIR ]]; then
    dir=$QUICKSHELL_SCREENSHOT_DIR
elif ! dir=$(qs ipc call screenshot directory); then
    echo "Cannot read the screenshot directory; make sure Quickshell is running and up to date." >&2
    qs ipc call notifications screenshotDirectoryFailed || echo "Could not send screenshot failure notification." >&2
    exit 1
fi
if [[ -z "$dir" ]]; then
    dir="$(xdg-user-dir PICTURES 2>/dev/null || echo "$HOME/Pictures")/Screenshots"
fi
mkdir -p "$dir" || exit 1
file="$dir/capture-$(date +%Y%m%d-%H%M%S-%3N).png"

if [[ "$mode" == window && -n "$NIRI_SOCKET" ]]; then
    if [[ "$option" == --satty ]]; then
        echo "Satty is not available for Niri window screenshots." >&2
        exit 1
    fi
    exec niri msg action screenshot-window
fi

if [[ "$mode" != screen ]] && ! command -v slurp >/dev/null; then
    echo "slurp not found." >&2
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
            echo "Unsupported compositor." >&2
            exit 1
        fi
        [[ -n "$boxes" ]] || { echo "No visible windows." >&2; exit 1; }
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
    qs ipc call notifications screenshotSaved "$file" || echo "Could not send screenshot notification." >&2
fi
