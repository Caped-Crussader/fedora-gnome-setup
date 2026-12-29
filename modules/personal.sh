#!/usr/bin/env bash
# The author's own pinned apps, app folders, workspace rules and VS Code extensions
source "$(dirname "$0")/../lib/common.sh"

load_dconf "$FILES/dconf/personal.dconf"
[[ -e $HOME/.zshrc.local ]] || cp "$FILES/zsh/zshrc.local" "$HOME/.zshrc.local"
if command -v code >/dev/null; then
    while read -r ext; do
        code --install-extension "$ext" || warn "VS Code extension not installed: $ext"
    done < "$FILES/vscode/extensions-personal.txt"
fi
