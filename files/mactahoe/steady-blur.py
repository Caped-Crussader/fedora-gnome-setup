#!/usr/bin/env python3
"""Keep MacTahoe's blur look the same on focused and unfocused windows.

The theme makes unfocused (:backdrop) windows solid. This removes those rules for
window backgrounds and sidebars, so the focused style always applies. It also makes
window backgrounds a little more see-through than MacTahoe's 75%.
Run again after every MacTahoe install.sh run.
"""
import os
import re

WINDOW_OPACITY = 60  # percent; lower shows more of the blur

HOME = os.path.expanduser("~")
FILES = [
    f"{HOME}/.config/gtk-4.0/gtk-Dark.css",
    f"{HOME}/.themes/MacTahoe-Dark/gtk-4.0/gtk.css",
    f"{HOME}/.themes/MacTahoe-Dark/gtk-4.0/gtk-dark.css",
    f"{HOME}/.themes/MacTahoe-Dark/gtk-3.0/gtk.css",
    f"{HOME}/.themes/MacTahoe-Dark/gtk-3.0/gtk-dark.css",
]
# selectors whose unfocused variant changes the window or sidebar background
TARGET = re.compile(
    r"^(\.background(\.csd)?:backdrop"
    r"|.*\.(sidebar|content)-pane(\.end|:first-child|:last-child)*:backdrop"
    r"(\.end|:first-child|:last-child|:dir\((ltr|rtl)\))*( banner > revealer > widget)?)$"
)


def clean(match):
    selectors = [" ".join(s.split()) for s in match.group(1).split(",")]
    keep = [s for s in selectors if not TARGET.match(s)]
    if len(keep) == len(selectors):
        return match.group(0)
    clean.removed += len(selectors) - len(keep)
    return "\n" + ",\n".join(keep) + " {" + match.group(2) + "}" if keep else ""


for path in FILES:
    if not os.path.isfile(path):
        print("missing:", path)
        continue
    with open(path) as f:
        css = f.read()
    clean.removed = 0
    new = re.sub(r"([^{};]+)\{([^{}]*)\}", clean, css)
    new = new.replace("@window_bg_color 75%, transparent", f"@window_bg_color {WINDOW_OPACITY}%, transparent")
    new = new.replace("rgba(36, 36, 36, 0.75)", f"rgba(36, 36, 36, {WINDOW_OPACITY / 100:g})")
    with open(path, "w") as f:
        f.write(new)
    print(f"{clean.removed:3} unfocused selectors removed: {path}")


# Dash to Panel's hover animation reads the icon position while GNOME is rebuilding the
# icon, which happens if the tile's colour changes on hover. Keep one colour in all states.
PANEL_FIX = """
/* dash-to-panel hover fix */
#dashtopanelScrollview .overview-tile,
#dashtopanelScrollview .overview-tile:hover,
#dashtopanelScrollview .overview-tile:focus,
#dashtopanelScrollview .overview-tile:active,
#dashtopanelScrollview .overview-tile:checked,
#dashtopanelScrollview .overview-tile:selected,
#dashtopanelScrollview .overview-tile:highlighted {
  color: #ffffff;
}
"""
for variant in ("MacTahoe-Dark", "MacTahoe-Dark-solid"):
    path = f"{HOME}/.themes/{variant}/gnome-shell/gnome-shell.css"
    if not os.path.isfile(path):
        continue
    with open(path) as f:
        css = f.read()
    if "dash-to-panel hover fix" in css:
        print("panel fix already there:", path)
        continue
    with open(path, "a") as f:
        f.write(PANEL_FIX)
    print("panel fix added:", path)
