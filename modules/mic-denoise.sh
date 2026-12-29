#!/usr/bin/env bash
# Always-on microphone noise removal with Easy Effects (RNNoise)
source "$(dirname "$0")/../lib/common.sh"

rpm -q easyeffects >/dev/null || dnf_install easyeffects
command -v pactl >/dev/null || dnf_install pulseaudio-utils
db="$HOME/.config/easyeffects/db/easyeffectsrc"
mic="$(pactl get-default-source)"
[[ $mic != easyeffects_source ]] || mic="$(sed -n 's/^inputDevice=//p' "$db")"
[[ -n $mic && $mic != *.monitor ]] || die "no microphone found; pick one in Settings > Sound first"

systemctl --user stop easyeffects-denoise.service 2>/dev/null || true
! pgrep -x easyeffects >/dev/null || die "Easy Effects is open; quit it and run this again"
put "$FILES/easyeffects/mic-denoise.json" "$HOME/.local/share/easyeffects/input/mic-denoise.json"

# activateMonitorChannelVolumes is essential: without it, muting the clean mic does not mute it.
# processAllOutputs=false leaves the speakers alone.
cat > "$CACHE/easyeffectsrc" <<C
[Audio]
activateMonitorChannelVolumes=true

[EffectsPipelines]
processAllInputs=true
processAllOutputs=false

[Presets]
lastLoadedInputPreset=mic-denoise

[StreamInputs]
inputDevice=$mic
plugins=rnnoise#0
useDefaultInputDevice=false

[Window]
enableServiceMode=true
C
put "$CACHE/easyeffectsrc" "$db"
put "$FILES/easyeffects/easyeffects-denoise.service" "$HOME/.config/systemd/user/easyeffects-denoise.service"
user_service easyeffects-denoise.service
for _ in {1..20}; do
    if [[ $(pactl list short sources) == *easyeffects_source* ]]; then
        pactl set-default-source easyeffects_source
        warn "Mic: mute it once in a call or recording and check that it really goes silent"
        exit 0
    fi
    sleep 0.5
done
die "Easy Effects started but its microphone did not appear"
