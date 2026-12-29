#!/usr/bin/env bash
# Start KiCad with the dark adw-gtk3 theme instead of MacTahoe
source "$(dirname "$0")/../lib/common.sh"

shopt -s nullglob
found=(/usr/share/applications/org.kicad.*.desktop)
[[ ${#found[@]} -gt 0 ]] || die "KiCad is not installed (sudo dnf install kicad)"
for f in "${found[@]}"; do
    sed 's/^Exec=/Exec=env GTK_THEME=adw-gtk3-dark /' "$f" > "$CACHE/${f##*/}"
    put "$CACHE/${f##*/}" "$HOME/.local/share/applications/${f##*/}"
done
