#!/usr/bin/env bash
# Put a blurred copy of the current wallpaper behind Vesktop. Run again after changing the
# wallpaper; an open Vesktop picks it up by itself.
#   DIM=0.65   lower is darker; use 1 for wallpapers that are already dark
set -euo pipefail
DIM="${DIM:-0.65}"
template="$HOME/.local/share/fedora-gnome-setup/vesktop-theme.css"
themes="${VESKTOP_CONFIG:-$HOME/.var/app/dev.vencord.Vesktop/config/vesktop}/themes"

wall="$(gsettings get org.gnome.desktop.background picture-uri-dark | tr -d "'")"
wall="$(python3 -I -c 'import sys,urllib.parse as u; print(u.unquote(u.urlparse(sys.argv[1]).path))' "$wall")"
[[ -f $wall ]] || { echo "Wallpaper not found: $wall" >&2; exit 1; }

tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
magick "${wall}[0]" -resize '1280x720^' -gravity center -extent 1280x720 -blur 0x30 \
    -evaluate multiply "$DIM" -strip -quality 88 "$tmp/bg.jpg"
python3 -I - "$template" "$tmp/bg.jpg" > "$tmp/theme.css" <<'P'
import base64, sys
css, image = open(sys.argv[1]).read(), open(sys.argv[2], "rb").read()
print(css.replace("@IMAGE@", base64.b64encode(image).decode()), end="")
P
mkdir -p "$themes"
cp "$tmp/theme.css" "$themes/blurred-wallpaper.theme.css"
echo "Vesktop theme written from $wall"
