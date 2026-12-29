NOTE: Made as a personal backup.

# Fedora GNOME setup

A dark, blurred, macOS-like GNOME desktop for Fedora, and the scripts to rebuild it after a fresh
install. Every part is a separate module, so you can take the whole thing or just one piece.

Made on Fedora 45 with GNOME 51.

![Ghostty running fastfetch, the media controls popup and the Files app over a forest wallpaper](screenshots/desktop.webp)

<table>
  <tr>
    <td width="50%"><a href="screenshots/btop.webp"><img src="screenshots/btop.webp" alt="btop in a see-through terminal, with the quick settings menu open"></a></td>
    <td width="50%"><a href="screenshots/vscode.webp"><img src="screenshots/vscode.webp" alt="VS Code with a blurred, see-through window, next to the Extensions app"></a></td>
  </tr>
  <tr>
    <td align="center">btop and quick settings</td>
    <td align="center">VS Code and the extensions</td>
  </tr>
  <tr>
    <td width="50%"><a href="screenshots/zen.webp"><img src="screenshots/zen.webp" alt="Zen Browser with a blurred tab sidebar, and the clipboard history menu"></a></td>
    <td width="50%"><a href="screenshots/discord.webp"><img src="screenshots/discord.webp" alt="Vesktop with a blurred background, and the notification and calendar menu"></a></td>
  </tr>
  <tr>
    <td align="center">Zen Browser and clipboard history</td>
    <td align="center">Vesktop, notifications and calendar</td>
  </tr>
  <tr>
    <td colspan="2"><a href="screenshots/spotifast-yazi.webp"><img src="screenshots/spotifast-yazi.webp" alt="Spotifast with a see-through olive theme, next to yazi in a see-through terminal"></a></td>
  </tr>
  <tr>
    <td colspan="2" align="center">Spotifast and yazi</td>
  </tr>
</table>

The screenshots use the purple accent. The scripts set a dark olive one, which you can
[change in Settings](#steps-you-do-by-hand).

## Install

```bash
git clone https://github.com/Caped-Crussader/fedora-gnome-setup.git
cd fedora-gnome-setup
./install.sh --list      # see what each module does
./install.sh all         # everything except the optional modules
```

Run it as your normal user. It asks for your password when it needs root. Then log out and back in.

To take only some parts, name them:

```bash
./install.sh packages            # the other modules need these packages
./install.sh theme icons cursor
```

Files it replaces, and a dump of all your GNOME settings, are saved first in
`~/.local/state/fedora-gnome-setup/backups/`. Modules can be run again safely.

## What you get

| Module         | What it does                                                                                                                                                                                                                                                                     |
| -------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `packages`   | Ghostty, VS Code, zsh, eza, bat, fzf, zoxide, btop, fastfetch, yazi, theme build tools. Adds the Ghostty and yazi COPRs, the VS Code repo and Flathub                                                                                                                            |
| `fonts`      | JetBrains Mono, and its Nerd Font version                                                                                                                                                                                                                                        |
| `wallpaper`  | Foggy forest, for the desktop and lock screen                                                                                                                                                                                                                                    |
| `cursor`     | Bibata Modern Ice                                                                                                                                                                                                                                                                |
| `icons`      | MacTahoe icons with the folders recoloured olive                                                                                                                                                                                                                                 |
| `theme`      | MacTahoe Dark for GTK, libadwaita and the shell, with two fixes ([below](#the-theme-fixes))                                                                                                                                                                                       |
| `extensions` | Blur my Shell, Dash to Panel, Tiling Shell, Vitals, Just Perfection, Media Controls, Clipboard Indicator, Auto Move Windows, User Themes and Background Logo, with their settings. Also a small extension that keeps the microphone slider and its device menu in quick settings |
| `desktop`    | Fonts, 24-hour clock, 4 fixed workspaces, focus follows mouse, flat mouse acceleration, shortcuts (Alt+M mutes the mic), a quieter alert sound                                                                                                                                   |
| `terminal`   | Ghostty in Catppuccin Macchiato, see-through, as the default terminal                                                                                                                                                                                                            |
| `shell`      | zsh, Oh My Zsh with autosuggestions, highlighting and autocomplete, the Starship prompt, btop, yazi, fastfetch and nano colours                                                                                                                                                  |
| `nvim`       | LazyVim with see-through Catppuccin colours that match VS Code                                                                                                                                                                                                                   |
| `vscode`     | Catppuccin Macchiato, icons, and a see-through window through Vibrancy Continued                                                                                                                                                                                                 |
| `zen`        | Zen Browser with the blurred wallpaper behind the tab sidebar, and its shortcuts                                                                                                                                                                                                 |
| `vesktop`    | Vesktop (Discord) with the [Translucence](https://github.com/CapnKitten/BetterDiscord) theme over the blurred wallpaper                                                                                                                                                           |
| `spotifast`  | [Spotifast](https://spotifast.rocks), a native Spotify client, with a see-through olive theme and Spotify's icon                                                                                                                                                                  |
| `grub`       | The Sekiro boot menu theme. Asks before touching GRUB                                                                                                                                                                                                                            |

These only run when you name them:

| Module           | What it does                                                                                                                                 |
| ---------------- | -------------------------------------------------------------------------------------------------------------------------------------------- |
| `nvidia-gpe10` | Lets the NVIDIA GPU sleep on the **Lenovo LOQ 15AHP9 (83DX)**. Refuses to run on other models ([below](#nvidia-battery-drain))          |
| `mic-denoise`  | Removes background noise from the mic for every app, with Easy Effects                                                                       |
| `kicad`        | Starts KiCad with the adw-gtk3 dark theme                                                                                                    |
| `personal`     | My pinned apps, app folders, workspace rules, push-to-talk keys, ROS shell lines and full VS Code extension list. Probably not what you want |

## Shortcuts

Changed from GNOME's defaults by the `desktop` module:

| Keys                                                 | Action                                      |
| ---------------------------------------------------- | ------------------------------------------- |
| Alt+M                                                | Mute or unmute the microphone               |
| Super+Tab, Shift+Super+Tab                           | Switch windows                              |
| Alt+Tab, Shift+Alt+Tab                               | Switch apps (Super+Tab no longer does this) |
| Super+Page Up / Page Down, or Super+Alt+Left / Right | Previous or next workspace                  |
| Ctrl+Alt+arrows                                      | No longer switch workspaces                 |

Added by the extensions, at their default keys:

| Keys               | Action                                       |
| ------------------ | -------------------------------------------- |
| Super+arrows       | Move the window between tiles (Tiling Shell) |
| Ctrl+F9            | Open the clipboard history                   |
| Ctrl+F11, Ctrl+F12 | Previous or next clipboard entry             |
| Ctrl+F10, Ctrl+F8  | Clear the clipboard history, private mode    |

In Zen, Alt+click opens a link in Glance, Ctrl+Shift+A opens add-ons, and the number keys that switch
workspaces are off. In the shell, `y` opens yazi and leaves you in the folder you quit from.

The `personal` module also makes right Super act as AltGr, and sets push to talk to Alt+1 in Discord
and Alt+Z in Vesktop.

VS Code, Neovim, Ghostty and nano use their default keys.

## Steps you do by hand

- **VS Code:** press Ctrl+Shift+P and run **Enable Vibrancy**. Repeat it after each VS Code update.
- **Zen:** open Zen once so it creates a profile, close it, then run `./install.sh zen`.
- **Zen mods:** install
  [Transparent Zen](https://zen-browser.app/mods/642854b5-88b4-4c40-b256-e035532109df/),
  [Bigger Mute Button](https://zen-browser.app/mods/5c4d7772-d963-4672-ab03-e9d541438881/) and
  [Custom MenuButton](https://zen-browser.app/mods/5bb07b6e-c89f-4f4a-a0ed-e483cc535594/).
- **Spotifast:** log in, close it, then run `./install.sh spotifast` again to set its theme.
- **Accent colour:** it is set to "Slate", which the theme shows as a dark olive. Pick any other in
  Settings > Appearance and the theme follows it.

## When something changes

| After you...                                        | Run                                                 |
| --------------------------------------------------- | --------------------------------------------------- |
| change the wallpaper                                | `zen-blur` and `vesktop-blur`, then restart Zen |
| change the screen or scaling                        | `zen-blur`, then restart Zen                      |
| update or reinstall MacTahoe                        | `./install.sh theme`                              |
| get a Vitals update and have an AMD + NVIDIA laptop | `./install.sh extensions`                         |
| upgrade GNOME                                       | `./install.sh extensions`                         |

`./install.sh extensions` and `desktop` also put those settings back to the ones in this repo.

## Details

### The theme fixes

MacTahoe's own installer overwrites both, so use the `theme` module instead of running it directly.

- `steady-blur.py`: MacTahoe makes unfocused windows solid. This keeps them see-through, and stops
  icons drifting on hover in Dash to Panel. It also lowers window opacity from 75% to 60%; to change
  that, edit `WINDOW_OPACITY` in `files/mactahoe/steady-blur.py` and run `./install.sh theme`.
- `accent.py`: makes the theme follow the accent colour picked in Settings. It runs as the
  `mactahoe-accent` user service. To change the olive, edit `CUSTOM` in
  `~/.local/share/mactahoe-tweaks/accent.py`.

Apps are only blurred if they are on Blur my Shell's application list.

### NVIDIA battery drain

Two separate things kept the NVIDIA GPU awake on a hybrid laptop:

- **Vitals** runs `nvidia-smi` in a loop, which wakes the GPU. On AMD + NVIDIA machines the
  `extensions` module patches Vitals to read only the AMD GPU.
- **A firmware bug on the LOQ 15AHP9** wakes the GPU about a second after it falls asleep. The
  `nvidia-gpe10` module turns that signal off at boot. Idle draw went from about 19-25 W to 12-15 W.
  HDMI hotplug with this fix is untested. Remove it once
  [NVIDIA issue 905](https://github.com/NVIDIA/open-gpu-kernel-modules/issues/905) is fixed for this model.

To check whether the GPU sleeps, read its state. Don't use `nvidia-smi`, because that wakes it.
Replace the address with your own from `lspci -D`:

```bash
cat /sys/bus/pci/devices/0000:01:00.0/power/runtime_status
```

The NVIDIA driver itself is not installed by these scripts; use RPM Fusion's `akmod-nvidia`.

## Undo

Copy files back from the backup folder. To restore all GNOME settings from before a run:

```bash
dconf load / < ~/.local/state/fedora-gnome-setup/backups/<time>/dconf-all.ini
```

- **Theme:** `systemctl --user disable --now mactahoe-accent`, delete `gtk.css` and `gtk-dark.css` in
  `~/.config/gtk-4.0`, and pick another theme in GNOME Tweaks.
- **GRUB:** restore `/etc/default/grub` from the backup, then
  `sudo grub2-mkconfig -o /boot/grub2/grub.cfg`.
- **NVIDIA fix:** `sudo systemctl disable --now nvidia-gpe10-fix`, then reboot.

## Credits and licence

My scripts and configs are under the [MIT licence](LICENSE). Everything else belongs to its authors;
see [THIRD_PARTY.md](THIRD_PARTY.md).
