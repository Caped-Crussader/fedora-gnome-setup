#!/usr/bin/env bash
# JetBrains Mono (interface) and JetBrainsMono Nerd Font (terminal, VS Code)
source "$(dirname "$0")/../lib/common.sh"

dnf_install jetbrains-mono-fonts-all
dest="$HOME/.local/share/fonts/JetBrainsMonoNerdFont"
tar="$(download https://github.com/ryanoasis/nerd-fonts/releases/download/v3.5.1/JetBrainsMono.tar.xz \
    04d5e8f903693f9dd13e16f867e994834e681eb3c72c0d337a770dcda09010cf JetBrainsMono-nerd-3.5.1.tar.xz)"
mkdir -p "$dest"
tar -xJf "$tar" -C "$dest"
fc-cache -f "$dest"
[[ $(fc-list) == *'JetBrainsMonoNL Nerd Font Mono'* ]] || die "the Nerd Font did not install"
say "fonts installed"
