#!/usr/bin/env bash
# Foggy forest wallpaper, for the desktop and lock screen
source "$(dirname "$0")/../lib/common.sh"

put "$FILES/wallpaper/jonas-eriksson-FNUis62WFD4-unsplash.jpg" "$HOME/.config/background"
for key in "background picture-uri" "background picture-uri-dark" "screensaver picture-uri"; do
    # shellcheck disable=SC2086
    gsettings set org.gnome.desktop.${key% *} ${key#* } "file://$HOME/.config/background"
done
gsettings set org.gnome.desktop.background picture-options zoom
