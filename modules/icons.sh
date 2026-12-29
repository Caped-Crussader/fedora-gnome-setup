#!/usr/bin/env bash
# MacTahoe icons with olive folders
source "$(dirname "$0")/../lib/common.sh"

OLIVE='#a8b290'   # folder colour; change it and run this module again
src="$(checkout https://github.com/vinceliuice/MacTahoe-icon-theme.git \
    839848b9a8a38a92a6936e30c4abe35cc6f2546d MacTahoe-icon-theme)"
icons="$HOME/.local/share/icons"
mkdir -p "$icons"

# The olive set is a recoloured copy of upstream's purple one.
(cd "$src" && ./install.sh -d "$icons" -t purple </dev/null)
new="$icons/MacTahoe-olive-dark"
rm -rf "$new"
cp -a "$icons/MacTahoe-purple-dark" "$new"
sed -i 's/MacTahoe-purple-dark/MacTahoe-olive-dark/g' "$new/index.theme"
find "$new/places/scalable" -type f -name '*.svg' -exec sed -i "s/#aa5adc/$OLIVE/Ig" {} +
gtk-update-icon-cache -qf "$new"
gsettings set org.gnome.desktop.interface icon-theme MacTahoe-olive-dark
