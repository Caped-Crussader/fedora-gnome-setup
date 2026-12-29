#!/usr/bin/env bash
# Neovim: LazyVim with see-through Catppuccin colours that match VS Code
source "$(dirname "$0")/../lib/common.sh"

dnf_install neovim ripgrep fd-find git gcc
conf="$HOME/.config/nvim"
if [[ ! -e $conf ]]; then
    src="$(checkout https://github.com/LazyVim/starter.git 803bc181d7c0d6d5eeba9274d9be49b287294d99 LazyVim-starter)"
    mkdir -p "$conf"
    git -C "$src" archive HEAD | tar -x -C "$conf"
    cp "$FILES/nvim/lazy-lock.json" "$conf/lazy-lock.json"   # the plugin versions this was made with
elif [[ ! -f $conf/lazyvim.json ]]; then
    warn "Your Neovim config is not a LazyVim setup, so it was left alone"
    exit 0
fi
put "$FILES/nvim/colorscheme.lua" "$conf/lua/plugins/colorscheme.lua"
say "plugins download the first time you open nvim"
