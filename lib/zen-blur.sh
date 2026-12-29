#!/usr/bin/env bash
# Blur the current wallpaper behind Zen's tab sidebar. Run again after changing the
# wallpaper, screen or scaling, then restart Zen. "--profile" only prints the profile folder.
#   PANEL=40   height of the top panel     DIM=0.75   lower is darker
set -euo pipefail
PANEL="${PANEL:-40}" DIM="${DIM:-0.75}"
template="$HOME/.local/share/fedora-gnome-setup/zen-userChrome.css"

root=
for d in "$HOME/.var/app/app.zen_browser.zen/.zen" "$HOME/.zen" "$HOME/.config/zen"; do
    if [[ -f $d/profiles.ini ]]; then root="$d"; break; fi
done
[[ -n $root ]] || { echo "No Zen profile yet." >&2; exit 3; }
# installs.ini names the profile Zen really opens; profiles.ini is the fallback
profile=
[[ ! -f $root/installs.ini ]] || profile="$(awk -F= '$1=="Default"{print $2; exit}' "$root/installs.ini")"
[[ -n $profile ]] || profile="$(awk -F= '/^\[/{p=""} $1=="Path"{p=$2} $1=="Default"&&$2==1{print p; exit}' "$root/profiles.ini")"
[[ -n $profile && -d $root/$profile ]] || { echo "No Zen profile yet." >&2; exit 3; }
chrome="$root/$profile/chrome" profile="$root/$profile"
[[ ${1:-} != --profile ]] || { echo "$profile"; exit; }

wall="$(gsettings get org.gnome.desktop.background picture-uri-dark | tr -d "'")"
wall="$(python3 -I -c 'import sys,urllib.parse as u; print(u.unquote(u.urlparse(sys.argv[1]).path))' "$wall")"
[[ -f $wall ]] || { echo "Wallpaper not found: $wall" >&2; exit 1; }

# size of the primary monitor after scaling
read -r W H < <(python3 -I - <<'P' 2>/dev/null || echo 1920 1080
from gi.repository import Gio
bus = Gio.bus_get_sync(Gio.BusType.SESSION)
name = "org.gnome.Mutter.DisplayConfig"
_, monitors, logical, _ = bus.call_sync(name, "/org/gnome/Mutter/DisplayConfig", name,
                                        "GetCurrentState", None, None, 0, 5000).unpack()
x, y, scale, transform, primary, mons, _ = next(l for l in logical if l[4])
mode = next(m for spec, modes, _ in monitors if spec == mons[0] for m in modes if m[6].get("is-current"))
w, h = (mode[1], mode[2]) if transform % 2 == 0 else (mode[2], mode[1])
print(round(w / scale), round(h / scale))
P
)

mkdir -p "$chrome"
css="$chrome/userChrome.css"
if [[ -f $css ]] && ! grep -q '^/\* Blurred tab sidebar for Zen' "$css"; then
    cp "$css" "$css.bak-$(date +%Y%m%d-%H%M%S)"
    echo "Your old userChrome.css was kept beside the new one, as userChrome.css.bak-*"
fi
magick "${wall}[0]" -resize 1360x -blur 0x30 -gravity center -crop 1280x720+0+0 +repage \
    -evaluate multiply "$DIM" -strip -quality 90 "$chrome/blurred-tabs.jpg" &
magick "${wall}[0]" -resize "${W}x${H}^" -gravity center -extent "${W}x${H}" -blur 0x25 \
    -evaluate multiply "$DIM" -strip -quality 90 "$chrome/blurred-screen.jpg" &
wait -n; wait -n
sed "s/@W@/$W/g; s/@H@/$H/g; s/@PANEL@/$PANEL/g" "$template" > "$css"

touch "$profile/user.js"
pref='user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);'
grep -qxF "$pref" "$profile/user.js" || echo "$pref" >> "$profile/user.js"
echo "Zen sidebar blurred for a ${W}x${H} desktop. Restart Zen to see it."
