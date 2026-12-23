#!/bin/bash
# Lunaccino runs this itself when permission is missing. By hand: sudo ./setup.sh
# Lets your user run exactly two commands without a password: disablesleep on and off.
# Undo with: sudo rm /etc/sudoers.d/lunaccino
set -euo pipefail
: "${SUDO_USER:?Run this with sudo}"
RULE=$(mktemp)
trap 'rm -f "$RULE"' EXIT
echo "$SUDO_USER ALL=(root) NOPASSWD: /usr/bin/pmset -a disablesleep 0, /usr/bin/pmset -a disablesleep 1" > "$RULE"
visudo -cf "$RULE"
install -m 0440 -o root -g wheel "$RULE" /etc/sudoers.d/lunaccino
echo "Installed /etc/sudoers.d/lunaccino"
