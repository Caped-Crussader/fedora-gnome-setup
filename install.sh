#!/usr/bin/env bash
# Fedora + GNOME setup. Run as your normal user; it asks for sudo when needed.
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"

DEFAULT=(packages fonts wallpaper cursor icons theme extensions desktop terminal shell nvim vscode zen vesktop spotifast grub)
OPTIONAL=(nvidia-gpe10 mic-denoise kicad personal)

usage() {
    cat <<U
Usage: ./install.sh [--yes] all            every default module, in order
       ./install.sh [--yes] MODULE...      only these modules
       ./install.sh --list                 what each module does

  --yes   do not ask before changing GRUB
U
}
list() {
    echo "Default modules:";  for m in "${DEFAULT[@]}";  do printf '  %-13s %s\n' "$m" "$(sed -n '2s/^# //p' "modules/$m.sh")"; done
    echo "Optional modules (only run when named):"; for m in "${OPTIONAL[@]}"; do printf '  %-13s %s\n' "$m" "$(sed -n '2s/^# //p' "modules/$m.sh")"; done
}

modules=()
for a in "$@"; do
    case "$a" in
        -h|--help) usage; exit ;;
        --list) list; exit ;;
        --yes) export ASSUME_YES=1 ;;
        all) modules+=("${DEFAULT[@]}") ;;
        *) [[ $a != */* && -f modules/$a.sh ]] || { echo "Unknown module: $a" >&2; usage >&2; exit 2; }
           modules+=("$a") ;;
    esac
done
[[ ${#modules[@]} -gt 0 ]] || { usage; echo; list; exit 2; }
[[ $EUID -ne 0 ]] || { echo "Run this as your normal user, not with sudo." >&2; exit 1; }
grep -q '^ID=fedora$' /etc/os-release || { echo "This is written for Fedora." >&2; exit 1; }

BACKUPS="$HOME/.local/state/fedora-gnome-setup/backups/$(date +%Y%m%d-%H%M%S)"
NOTES="$(mktemp)"; trap 'rm -f "$NOTES"' EXIT
export BACKUPS NOTES

failed=()
for m in "${modules[@]}"; do
    printf '\n\033[1m== %s\033[0m\n' "$m"
    bash "modules/$m.sh" || failed+=("$m")
done

echo
[[ ! -d $BACKUPS ]] || echo "Replaced files and old settings were saved in $BACKUPS"
if [[ -s $NOTES ]]; then echo "Still to do or check:"; sed 's/^/  - /' "$NOTES"; fi
if [[ ${#failed[@]} -gt 0 ]]; then echo "FAILED: ${failed[*]}  (fix the error above, then run: ./install.sh ${failed[*]})"; exit 1; fi
echo "Done. Log out and back in to load the extensions and the shell theme."
