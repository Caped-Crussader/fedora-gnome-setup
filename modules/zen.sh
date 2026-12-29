#!/usr/bin/env bash
# Zen Browser with a blurred wallpaper behind the tab sidebar, and its shortcuts
source "$(dirname "$0")/../lib/common.sh"

flatpak_install app.zen_browser.zen
install -Dm755 "$REPO/lib/zen-blur.sh" "$HOME/.local/bin/zen-blur"
install -Dm644 "$FILES/zen/userChrome.css" "$DATA/zen-userChrome.css"

if ! profile="$("$HOME/.local/bin/zen-blur" --profile 2>/dev/null)"; then
    warn "Zen: open it once so it creates a profile, close it, then run: ./install.sh zen"
    exit 0
fi
"$HOME/.local/bin/zen-blur"
put "$FILES/zen/customKeys.json" "$profile/customKeys.json"
for pref in 'user_pref("zen.theme.border-radius", 24);' \
            'user_pref("zen.glance.activation-modifiers", "alt");'; do
    grep -qxF "$pref" "$profile/user.js" || echo "$pref" >> "$profile/user.js"
done
warn "Zen: add the mods listed in the README by hand, then restart Zen"
