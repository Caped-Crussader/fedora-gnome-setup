#!/usr/bin/env bash
# GNOME settings: fonts, clock, keyboard shortcuts, workspaces, quiet alert sound
source "$(dirname "$0")/../lib/common.sh"

sounds="$HOME/.local/share/sounds/__custom"
mkdir -p "$sounds"
printf '[Sound Theme]\nName=Custom\nInherits=freedesktop\nDirectories=.\n' > "$sounds/index.theme"
for s in bell-terminal bell-window-system; do
    ln -sfn /usr/share/sounds/gnome/default/alerts/click.ogg "$sounds/$s.ogg"
done
load_dconf "$FILES/dconf/desktop.dconf"
