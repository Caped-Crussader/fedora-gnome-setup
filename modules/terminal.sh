#!/usr/bin/env bash
# Ghostty theme, and Ghostty as the default terminal
source "$(dirname "$0")/../lib/common.sh"

put "$FILES/ghostty/config" "$HOME/.config/ghostty/config"
mkdir -p "$HOME/.config"
printf 'com.mitchellh.ghostty.desktop\n' > "$CACHE/xdg-terminals.list"
put "$CACHE/xdg-terminals.list" "$HOME/.config/xdg-terminals.list"
