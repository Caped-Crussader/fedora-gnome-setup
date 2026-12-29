#!/usr/bin/env bash
# zsh with Oh My Zsh, plugins and the Starship prompt; btop, yazi, fastfetch and nano colours
source "$(dirname "$0")/../lib/common.sh"

omz="$HOME/.oh-my-zsh"
[[ -d $omz ]] || git clone -q --depth 1 https://github.com/ohmyzsh/ohmyzsh.git "$omz"
for repo in zsh-users/zsh-autosuggestions zsh-users/zsh-syntax-highlighting marlonrichert/zsh-autocomplete; do
    dir="$omz/custom/plugins/${repo#*/}"
    [[ -d $dir ]] || git clone -q --depth 1 "https://github.com/$repo.git" "$dir"
done

if ! command -v starship >/dev/null && [[ ! -x $HOME/.local/bin/starship ]]; then
    mkdir -p "$HOME/.local/bin"
    curl -fsSL -o "$CACHE/starship-install.sh" https://starship.rs/install.sh
    sh "$CACHE/starship-install.sh" -y -b "$HOME/.local/bin" >/dev/null
fi

put "$FILES/zsh/zshrc" "$HOME/.zshrc"
put "$FILES/zsh/starship.toml" "$HOME/.config/starship.toml"
put "$FILES/btop/btop.conf" "$HOME/.config/btop/btop.conf"
put "$FILES/fastfetch/config.jsonc" "$HOME/.config/fastfetch/config.jsonc"
put "$FILES/yazi/theme.toml" "$HOME/.config/yazi/theme.toml"
for f in "$FILES"/yazi/everforest-olive.yazi/*; do
    put "$f" "$HOME/.config/yazi/flavors/everforest-olive.yazi/${f##*/}"
done
put "$FILES/nano/nanorc" "$HOME/.config/nano/nanorc"

if [[ $(getent passwd "$USER" | cut -d: -f7) != */zsh ]]; then
    sudo usermod -s /usr/bin/zsh "$USER"
    say "zsh is your login shell from the next login"
fi
