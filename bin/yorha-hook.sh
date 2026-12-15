#!/bin/bash
NAME=$(echo "$1" | tr '[:upper:] ' '[:lower:]-')
case "$NAME" in
  yorha)      SRC=~/.config/yorha/gtk-light.css ;;
  yorha-dark) SRC=~/.config/yorha/gtk-dark.css ;;
  *) exit 0 ;;
esac
mkdir -p ~/.config/gtk-3.0 ~/.config/gtk-4.0
cp "$SRC" ~/.config/gtk-4.0/gtk.css
cp "$SRC" ~/.config/gtk-3.0/gtk.css
if [ -x /usr/local/bin/yorha-unlock-apply ]; then
  (setsid sudo -n /usr/local/bin/yorha-unlock-apply "$NAME" >/dev/null 2>&1 &)
fi
