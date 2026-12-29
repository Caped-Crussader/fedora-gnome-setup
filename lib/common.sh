# Shared helpers, sourced by every module.
# shellcheck shell=bash
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck disable=SC2034  # used by the modules
FILES="$REPO/files"
DATA="$HOME/.local/share/fedora-gnome-setup"      # files the desktop keeps using
CACHE="$HOME/.cache/fedora-gnome-setup"           # downloads and upstream clones
BACKUPS="${BACKUPS:-$HOME/.local/state/fedora-gnome-setup/backups/$(date +%Y%m%d-%H%M%S)}"
mkdir -p "$DATA" "$CACHE"

say()  { printf '  %s\n' "$*"; }
warn() { printf '  \033[33m! %s\033[0m\n' "$*" >&2; [[ -z ${NOTES:-} ]] || printf '%s\n' "$*" >> "$NOTES"; }
die()  { printf '  \033[31m✗ %s\033[0m\n' "$*" >&2; exit 1; }

confirm() {  # confirm "question"; --yes answers yes
    [[ ${ASSUME_YES:-0} == 1 ]] && return 0
    [[ -t 0 ]] || return 1
    local reply; read -rp "  $1 [y/N] " reply; [[ $reply == [yY]* ]]
}

# Copy the current version of a file (even a symlink's target) to the backup folder.
backup() {
    [[ -e $1 ]] || return 0
    local to="$BACKUPS/${1#/}"
    mkdir -p "$(dirname "$to")"
    [[ -e $to ]] || cp -L "$1" "$to"
}

# put SRC DEST: back up DEST, then replace it. Does nothing if they are already the same.
put() {
    [[ -f $2 && "$(sha256sum < "$1")" == "$(sha256sum < "$2")" ]] && return 0
    backup "$2"
    mkdir -p "$(dirname "$2")"
    cp "$1" "$2"
    say "wrote ${2/#$HOME/\~}"
}

dnf_install() { sudo dnf install -y "$@"; }

flatpak_install() {  # Fedora lets administrators do this without a password in a desktop session
    flatpak info "$1" >/dev/null 2>&1 || flatpak install -y --noninteractive flathub "$1" \
        || sudo flatpak install -y --noninteractive flathub "$1"
}

# checkout URL COMMIT NAME: clone an upstream repo at a known-good commit, print its path.
checkout() {
    local dir="$CACHE/$3"
    [[ -d $dir/.git ]] || { git init -q "$dir"; git -C "$dir" remote add origin "$1"; }
    git -C "$dir" cat-file -e "$2^{commit}" 2>/dev/null || git -C "$dir" fetch -q --depth 1 origin "$2"
    git -C "$dir" checkout -q -f "$2"
    echo "$dir"
}

# download URL SHA256 NAME: fetch into the cache, check it, print its path.
download() {
    local file="$CACHE/$3"
    if ! echo "$2  $file" | sha256sum -c --status 2>/dev/null; then
        curl -fL --retry 3 -sS -o "$file" "$1"
        echo "$2  $file" | sha256sum -c --status || { rm -f "$file"; die "checksum mismatch: $1"; }
    fi
    echo "$file"
}

load_dconf() {  # back up everything once per run, then merge the file in
    [[ -e $BACKUPS/dconf-all.ini ]] || { mkdir -p "$BACKUPS"; dconf dump / > "$BACKUPS/dconf-all.ini"; }
    dconf load / < "$1"
}

user_service() {  # enable and (re)start a user service, if a user systemd is running
    if systemctl --user show-environment >/dev/null 2>&1; then
        systemctl --user daemon-reload
        systemctl --user enable "$1"
        systemctl --user restart "$1"
    else
        warn "No user systemd here. Run later: systemctl --user enable --now $1"
    fi
}

has_gpu() {  # has_gpu 0x10de (NVIDIA) | 0x1002 (AMD) | 0x8086 (Intel)
    local d
    for d in /sys/bus/pci/devices/*; do
        [[ $(<"$d/class") == 0x03* && $(<"$d/vendor") == "$1" ]] && return 0
    done
    return 1
}
