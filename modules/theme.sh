#!/usr/bin/env bash
# MacTahoe GTK and shell theme, with steady blur and accent colour support
source "$(dirname "$0")/../lib/common.sh"

src="$(checkout https://github.com/vinceliuice/MacTahoe-gtk-theme.git \
    1e45e19f510edb8cde18fa84d6cd5319f60b086b MacTahoe-gtk-theme)"
tweaks="$HOME/.local/share/mactahoe-tweaks"
mkdir -p "$HOME/.themes" "$tweaks"
backup "$HOME/.config/gtk-4.0/gtk.css"

# -l: also libadwaita apps, -b: the see-through version for Blur my Shell
# (upstream's progress animation fails without a TERM)
(cd "$src" && TERM="${TERM:-xterm-256color}" ./install.sh -d "$HOME/.themes" -l -b -c dark -o normal </dev/null)

# Upstream's installer overwrites both patches below, so always run it through this module.
cp "$FILES/mactahoe/steady-blur.py" "$FILES/mactahoe/accent.py" "$tweaks/"
python3 "$tweaks/steady-blur.py"

gsettings set org.gnome.desktop.interface color-scheme prefer-dark
gsettings set org.gnome.desktop.interface gtk-theme MacTahoe-Dark
gsettings set org.gnome.shell.extensions.user-theme name MacTahoe-Dark
python3 "$tweaks/accent.py"
put "$FILES/mactahoe/mactahoe-accent.service" "$HOME/.config/systemd/user/mactahoe-accent.service"
user_service mactahoe-accent.service

# let Flatpak apps read the theme
flatpak override --user --filesystem=xdg-config/gtk-3.0:ro --filesystem=xdg-config/gtk-4.0:ro
