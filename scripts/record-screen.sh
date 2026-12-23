#!/bin/sh

set -eu

directory=$1
output=$2
system_audio=$3
microphone=$4
format=${5:-mp4}
child=
modules=
stopping=false
file=

cleanup() {
    for module in $modules; do
        pactl unload-module "$module" || echo "Failed to unload audio module $module" >&2
    done
    if [ -n "$file" ] && [ ! -s "$file" ]; then
        rm -f -- "$file"
    fi
}

stop() {
    stopping=true
    if [ -n "$child" ]; then
        kill -TERM "$child" 2>/dev/null || true
    fi
}

trap 'cleanup' EXIT
trap 'stop' INT TERM HUP

case "$format" in
    mp4|mkv|webm) ;;
    *) echo "Unsupported recording format: $format" >&2; exit 1 ;;
esac

command -v wf-recorder >/dev/null || { echo "wf-recorder not found" >&2; exit 1; }
mkdir -p -- "$directory"
file=$(mktemp "$directory/Recording-$(date +%Y-%m-%d_%H-%M-%S)-XXXXXX.$format")

set -- -y -o "$output" -f "$file"
audio_codec=aac
if [ "$format" = webm ]; then
    set -- "$@" -c libvpx-vp9
    audio_codec=libopus
fi
if [ "$system_audio" = true ] || [ "$microphone" = true ]; then
    command -v pactl >/dev/null || { echo "pactl not found" >&2; exit 1; }
    if [ "$system_audio" = true ] && [ "$microphone" = true ]; then
        sink="quickshell_recording_$$"
        system_source="$(pactl get-default-sink).monitor"
        mic_source=$(pactl get-default-source)
        module=$(pactl load-module module-null-sink "sink_name=$sink")
        modules="$module $modules"
        module=$(pactl load-module module-loopback "source=$system_source" "sink=$sink" latency_msec=20)
        modules="$module $modules"
        module=$(pactl load-module module-loopback "source=$mic_source" "sink=$sink" latency_msec=20)
        modules="$module $modules"
        source="$sink.monitor"
    elif [ "$system_audio" = true ]; then
        source="$(pactl get-default-sink).monitor"
    else
        source=$(pactl get-default-source)
    fi
    set -- "$@" "--audio=$source" -C "$audio_codec"
fi

if [ "$stopping" = true ]; then
    exit 1
fi

wf-recorder "$@" &
child=$!
printf 'READY %s\n' "$file"
status=0
wait "$child" || status=$?
if [ "$stopping" = true ]; then
    status=0
    wait "$child" || status=$?
fi
if [ "$status" -eq 0 ] && [ ! -s "$file" ]; then
    echo "Recording file is empty" >&2
    status=1
fi
exit "$status"
