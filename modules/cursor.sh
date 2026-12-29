#!/usr/bin/env bash
# Bibata Modern Ice cursor
source "$(dirname "$0")/../lib/common.sh"

tar="$(download https://github.com/ful1e5/Bibata_Cursor/releases/download/v2.0.7/Bibata-Modern-Ice.tar.xz \
    a68cae60c4dc706350e194ebc91c5fe48bc7bc9d59e119555834a2a7ee5078ef Bibata-Modern-Ice-2.0.7.tar.xz)"
mkdir -p "$HOME/.local/share/icons"
tar -xJf "$tar" -C "$HOME/.local/share/icons"
gsettings set org.gnome.desktop.interface cursor-theme Bibata-Modern-Ice
