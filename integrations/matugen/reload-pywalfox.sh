#!/bin/sh
set -eu

if command -v pywalfox >/dev/null 2>&1; then
    exec pywalfox update
elif [ -x "$HOME/.local/bin/pywalfox" ]; then
    exec "$HOME/.local/bin/pywalfox" update
fi

echo "pywalfox is not installed or not in PATH" >&2
exit 1
