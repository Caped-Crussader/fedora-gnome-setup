#!/usr/bin/env bash
# GNOME extensions with their settings, plus the always-visible mic slider
source "$(dirname "$0")/../lib/common.sh"

EGO=(blur-my-shell@aunetx clipboard-indicator@tudmotu.com dash-to-panel@jderose9.github.com
     tilingshell@ferrarodomenico.com Vitals@CoreCoding.com
     just-perfection-desktop@just-perfection media-controller@naimur)
PACKAGED=(user-theme@gnome-shell-extensions.gcampax.github.com
          auto-move-windows@gnome-shell-extensions.gcampax.github.com background-logo@fedorahosted.org)
LOCAL=(always-show-mic@vaibhav.local)

shell="$(gnome-shell --version | grep -oE '[0-9]+' | head -1)"
dir="$HOME/.local/share/gnome-shell/extensions"
mkdir -p "$dir"
enable=("${PACKAGED[@]}")

for uuid in "${EGO[@]}"; do
    path="$(curl -fsS -G https://extensions.gnome.org/extension-info/ --data-urlencode "uuid=$uuid" \
        -d "shell_version=$shell" | jq -r '.download_url // empty')" || path=
    if [[ -z $path ]]; then warn "$uuid has no version for GNOME $shell yet, skipped"; continue; fi
    curl -fsSL -o "$CACHE/$uuid.zip" "https://extensions.gnome.org$path"
    gnome-extensions install --force "$CACHE/$uuid.zip"
    say "installed $uuid"
    enable+=("$uuid")
done

for uuid in "${LOCAL[@]}"; do
    mkdir -p "$dir/$uuid"
    cp "$FILES/extensions/$uuid/"* "$dir/$uuid/"
    if ! jq -e --arg v "$shell" '.["shell-version"] | index($v)' "$dir/$uuid/metadata.json" >/dev/null; then
        warn "$uuid is only tested on GNOME 51; add \"$shell\" to its metadata.json to try it"
    fi
    enable+=("$uuid")
done

# Vitals polls nvidia-smi, which keeps a hybrid laptop's NVIDIA GPU awake and drains the
# battery. On AMD + NVIDIA machines, make it read only the AMD GPU.
vitals="$dir/Vitals@CoreCoding.com"
if [[ -d $vitals ]] && has_gpu 0x1002 && has_gpu 0x10de; then
    if patch --dry-run -sfp1 -d "$vitals" < "$FILES/patches/vitals-amd-gpu.patch" >/dev/null; then
        patch -sp1 -d "$vitals" < "$FILES/patches/vitals-amd-gpu.patch"
        say "patched Vitals to leave the NVIDIA GPU asleep"
    else
        warn "The Vitals patch no longer fits this Vitals version, so Vitals may keep the NVIDIA GPU awake"
    fi
fi

load_dconf "$FILES/dconf/extensions.dconf"
put "$FILES/fedora-black.png" "$DATA/fedora-black.png"
dconf write /org/gnome/shell/extensions/dash-to-panel/show-apps-icon-file "'$DATA/fedora-black.png'"

# A running shell does not know new extensions until the next login, so edit the list directly.
python3 - "${enable[@]}" <<'P'
import sys
from gi.repository import Gio
s = Gio.Settings.new("org.gnome.shell")
on, off = s.get_strv("enabled-extensions"), s.get_strv("disabled-extensions")
s.set_strv("enabled-extensions", on + [u for u in sys.argv[1:] if u not in on])
s.set_strv("disabled-extensions", [u for u in off if u not in sys.argv[1:]])
s.set_boolean("disable-user-extensions", False)
Gio.Settings.sync()
P
