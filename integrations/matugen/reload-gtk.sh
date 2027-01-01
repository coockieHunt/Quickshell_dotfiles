#!/bin/sh
set -eu

export DBUS_SESSION_BUS_ADDRESS="${DBUS_SESSION_BUS_ADDRESS:-unix:path=/run/user/$(id -u)/bus}"
theme=$(gsettings get org.gnome.desktop.interface gtk-theme)
gsettings set org.gnome.desktop.interface gtk-theme "''"
sleep 0.3
gsettings set org.gnome.desktop.interface gtk-theme "$theme"
