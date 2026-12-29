#!/usr/bin/env bash
# Repositories and packages the other modules need
source "$(dirname "$0")/../lib/common.sh"

dnf_install dnf-plugins-core
sudo dnf -y copr enable scottames/ghostty
sudo dnf -y copr enable lihaohong/yazi
if [[ ! -e /etc/yum.repos.d/vscode.repo ]]; then
    sudo tee /etc/yum.repos.d/vscode.repo >/dev/null <<'R'
[code]
name=Visual Studio Code
baseurl=https://packages.microsoft.com/yumrepos/vscode
enabled=1
autorefresh=1
type=rpm-md
gpgcheck=1
gpgkey=https://packages.microsoft.com/keys/microsoft.asc
R
fi

# theme build tools, GNOME extras, then terminal tools
dnf_install git curl jq unzip patch flatpak ImageMagick python3-gobject dconf \
    sassc glib2-devel libxml2 gtk-murrine-engine gtk-update-icon-cache adw-gtk3-theme \
    gnome-tweaks gnome-shell-extension-user-theme gnome-shell-extension-auto-move-windows \
    gnome-shell-extension-background-logo \
    ghostty zsh eza bat fzf zoxide btop fastfetch yazi nano code

# system-wide, like Fedora's own Flatpak setup
sudo flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
sudo flatpak remote-modify --enable flathub
