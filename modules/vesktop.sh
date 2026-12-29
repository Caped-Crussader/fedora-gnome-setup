#!/usr/bin/env bash
# Vesktop (Discord with Vencord) with a blurred wallpaper behind it
source "$(dirname "$0")/../lib/common.sh"

flatpak_install dev.vencord.Vesktop
install -Dm755 "$REPO/lib/vesktop-blur.sh" "$HOME/.local/bin/vesktop-blur"
install -Dm644 "$FILES/vesktop/blurred-wallpaper.theme.css" "$DATA/vesktop-theme.css"
"$HOME/.local/bin/vesktop-blur"

# Discord's icon, which the icon theme has
exported="$(flatpak info --show-location dev.vencord.Vesktop)/export/share/applications/dev.vencord.Vesktop.desktop"
sed 's/^Icon=.*/Icon=com.discordapp.Discord/' "$exported" > "$CACHE/vesktop.desktop"
put "$CACHE/vesktop.desktop" "$HOME/.local/share/applications/dev.vencord.Vesktop.desktop"

# Turn the theme on. Vesktop rewrites this file while it runs, so it has to be closed.
settings="$HOME/.var/app/dev.vencord.Vesktop/config/vesktop/settings/settings.json"
theme=blurred-wallpaper.theme.css
[[ -s $settings ]] || { mkdir -p "$(dirname "$settings")"; echo '{}' > "$settings"; }
jq -e --arg t $theme '.enabledThemes // [] | index($t)' "$settings" >/dev/null && exit 0
if [[ $(flatpak ps --columns=application) == *dev.vencord.Vesktop* ]]; then
    warn "Vesktop is open: turn on 'Blurred Wallpaper' in its Settings > Vencord > Themes"
    exit 0
fi
backup "$settings"
jq --arg t $theme '.enabledThemes = (.enabledThemes // []) + [$t]' "$settings" > "$CACHE/vesktop.json"
cat "$CACHE/vesktop.json" > "$settings"
