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

The screenshots use the purple accent; the default is dark olive. Change it in Settings > Appearance.

## Install

```bash
git clone https://github.com/Caped-Crussader/fedora-gnome-setup.git
cd fedora-gnome-setup
./install.sh --list      # see what each module does
./install.sh all         # everything except the optional modules
./install.sh packages theme icons   # or only some (the others need packages)
```

Run it as your normal user, then log out and back in. Modules can be run again safely. Replaced files
and your old GNOME settings are saved in `~/.local/state/fedora-gnome-setup/backups/`.

## Modules

| Module       | What it sets up                                                              |
| ------------ | ---------------------------------------------------------------------------- |
| `packages`   | Command-line tools, Ghostty, VS Code, and the repos they come from           |
| `fonts`      | JetBrains Mono and its Nerd Font version                                     |
| `wallpaper`  | Foggy forest, for the desktop and lock screen                                |
| `cursor`     | Bibata Modern Ice                                                            |
| `icons`      | MacTahoe with olive folders                                                  |
| `theme`      | MacTahoe Dark for GTK, libadwaita and the shell                              |
| `extensions` | Blur my Shell, Dash to Panel, Tiling Shell, Vitals and others, with settings |
| `desktop`    | Fonts, clock, 4 fixed workspaces, focus follows mouse, shortcuts             |
| `terminal`   | Ghostty in see-through Catppuccin Macchiato                                  |
| `shell`      | zsh, Oh My Zsh, Starship, btop, yazi, fastfetch, nano                        |
| `nvim`       | LazyVim with see-through Catppuccin                                          |
| `vscode`     | Catppuccin Macchiato and a see-through window                                |
| `zen`        | Zen Browser with a blurred sidebar                                           |
| `vesktop`    | Vesktop (Discord) with the Translucence theme                                |
| `spotifast`  | [Spotifast](https://spotifast.rocks), a Spotify client, with an olive theme  |
| `grub`       | Sekiro boot menu theme; asks first                                           |

Optional, only run when named:

| Module         | What it sets up                                                                              |
| -------------- | -------------------------------------------------------------------------------------------- |
| `nvidia-gpe10` | Lets the NVIDIA GPU sleep on the **Lenovo LOQ 15AHP9 (83DX)** only; HDMI hotplug is untested |
| `mic-denoise`  | Mic noise removal for every app, with Easy Effects                                           |
| `kicad`        | KiCad with a dark theme                                                                      |
| `personal`     | My own apps, workspace rules and keys. Probably not what you want                            |

The NVIDIA driver is not included; use RPM Fusion's `akmod-nvidia`.

## Shortcuts

| Keys                                     | Action                                |
| ---------------------------------------- | ------------------------------------- |
| Alt+M                                    | Mute or unmute the microphone         |
| Super+Tab / Alt+Tab                      | Switch windows / apps                 |
| Super+Page Up/Down, Super+Alt+Left/Right | Switch workspace                      |
| Super+arrows                             | Move the window between tiles         |
| Ctrl+F9                                  | Clipboard history                     |
| `y` in the shell                         | Open yazi and stay in its last folder |

## Steps you do by hand

- **VS Code:** press Ctrl+Shift+P and run **Enable Vibrancy**, again after each update.
- **Zen:** open it once, close it, run `./install.sh zen`, then install the mods
  [Transparent Zen](https://zen-browser.app/mods/642854b5-88b4-4c40-b256-e035532109df/),
  [Bigger Mute Button](https://zen-browser.app/mods/5c4d7772-d963-4672-ab03-e9d541438881/) and
  [Custom MenuButton](https://zen-browser.app/mods/5bb07b6e-c89f-4f4a-a0ed-e483cc535594/).
- **Spotifast:** log in, close it, then run `./install.sh spotifast` again.
- **New wallpaper:** run `zen-blur` and `vesktop-blur`, then restart Zen.
- **New screen or scaling:** run `zen-blur`, then restart Zen.
- **After updating MacTahoe:** run `./install.sh theme`.
- **After upgrading GNOME, or Vitals on an AMD + NVIDIA laptop:** run `./install.sh extensions`.

## Undo

Copy files back from the backup folder, and restore the GNOME settings with:

```bash
dconf load / < ~/.local/state/fedora-gnome-setup/backups/<time>/dconf-all.ini
```

- **Theme:** `systemctl --user disable --now mactahoe-accent`, delete `gtk.css` and `gtk-dark.css` in
  `~/.config/gtk-4.0`, and pick another theme in GNOME Tweaks.
- **GRUB:** restore `/etc/default/grub`, then `sudo grub2-mkconfig -o /boot/grub2/grub.cfg`.
- **NVIDIA fix:** `sudo systemctl disable --now nvidia-gpe10-fix`, then reboot.

## Licence

My scripts and configs are [MIT](LICENSE). Everything else belongs to its authors; see
[THIRD_PARTY.md](THIRD_PARTY.md).
