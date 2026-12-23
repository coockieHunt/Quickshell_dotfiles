#!/bin/sh
script_dir=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd) || exit 1
exec bash "$script_dir/shot.sh" window "$@"
