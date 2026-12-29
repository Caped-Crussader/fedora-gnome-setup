#!/usr/bin/env bash
# Spotifast (native Spotify client) with a see-through olive theme and Spotify's icon
source "$(dirname "$0")/../lib/common.sh"

if ! command -v spotifast >/dev/null; then
    # official installer; it checks the package repo's signing key
    curl -fsSL -o "$CACHE/spotifast-install.sh" https://spotifast.rocks/install
    sh "$CACHE/spotifast-install.sh"
fi

launcher="$HOME/.local/share/applications/spotifast.desktop"
sed 's/^Icon=.*/Icon=com.spotify.Client/' /usr/share/applications/spotifast.desktop > "$CACHE/spotifast.desktop"
put "$CACHE/spotifast.desktop" "$launcher"
update-desktop-database "$HOME/.local/share/applications" 2>/dev/null || true
xdg-mime default spotifast.desktop x-scheme-handler/spotify

put "$FILES/spotifast/MacTahoe Glass.json" "$HOME/.config/spotifast/themes/MacTahoe Glass.json"

settings="$HOME/.config/spotifast/settings.json"
if [[ -f $settings ]]; then
    if pgrep -x spotifast >/dev/null; then warn "Spotifast is running; close it and run: ./install.sh spotifast"; exit 0; fi
    backup "$settings"
    jq '. + {theme:"dark", custom_theme:"MacTahoe Glass.json", accent_from_art:false, bitrate:320, gapless:true}' \
        "$settings" > "$CACHE/spotifast.json"
    cat "$CACHE/spotifast.json" > "$settings"
else
    warn "Spotifast: open it, log in, close it, then run ./install.sh spotifast again for the theme"
fi
