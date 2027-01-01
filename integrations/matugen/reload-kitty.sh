#!/bin/sh
set -eu

if pids=$(pgrep -u "$(id -u)" -x kitty); then
    for pid in $pids; do
        kill -USR1 "$pid"
    done
else
    status=$?
    if [ "$status" -ne 1 ]; then
        echo "Unable to find kitty processes" >&2
        exit "$status"
    fi
fi
