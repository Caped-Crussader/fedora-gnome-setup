#!/usr/bin/env bash
# Sekiro GRUB theme (asks first)
source "$(dirname "$0")/../lib/common.sh"

[[ -f /etc/default/grub ]] || { warn "No /etc/default/grub here, GRUB theme skipped"; exit 0; }
confirm "Change the boot menu's look? This edits /etc/default/grub and rebuilds grub.cfg." \
    || { warn "GRUB theme skipped; run ./install.sh grub when you want it"; exit 0; }

src="$(checkout https://github.com/semimqmo/sekiro_grub_theme.git \
    1b1e3840e9c378f4400bed2a8940f4ded364ba3f sekiro_grub_theme)"
backup /etc/default/grub
sudo mkdir -p /usr/share/grub/themes
sudo cp -r "$src/Sekiro" /usr/share/grub/themes/

set_grub() {  # set_grub KEY VALUE: replace the key's line, or add it
    sudo sed -i "/^$1=/d" /etc/default/grub
    echo "$1=$2" | sudo tee -a /etc/default/grub >/dev/null
}
set_grub GRUB_TERMINAL_OUTPUT '"gfxterm"'
set_grub GRUB_GFXMODE '2560x1440,auto'
set_grub GRUB_FONT /boot/grub2/fonts/unicode.pf2
set_grub GRUB_THEME '"/usr/share/grub/themes/Sekiro/theme.txt"'
if ! sudo grub2-mkconfig -o /boot/grub2/grub.cfg; then
    sudo cp "$BACKUPS/etc/default/grub" /etc/default/grub
    die "grub2-mkconfig failed, so /etc/default/grub was put back as it was"
fi
