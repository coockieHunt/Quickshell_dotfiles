#!/bin/sh
set -eu

case "${1:-kde}" in
    qt5ct|qt6ct)
        marker=$(mktemp "$HOME/.config/$1/.matugen-reload.XXXXXX")
        rm -- "$marker"
        ;;
    kde)
        export DBUS_SESSION_BUS_ADDRESS="${DBUS_SESSION_BUS_ADDRESS:-unix:path=/run/user/$(id -u)/bus}"
        kbuildsycoca6
        dbus-send --session --type=signal /KGlobalSettings \
            org.kde.KGlobalSettings.notifyChange int32:0 int32:0
        ;;
    *)
        echo "Usage: $0 [qt5ct|qt6ct|kde]" >&2
        exit 2
        ;;
esac
