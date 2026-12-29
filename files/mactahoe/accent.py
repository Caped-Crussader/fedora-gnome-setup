#!/usr/bin/env python3
"""Make MacTahoe-Dark follow the accent picked in Settings, with "slate" replaced by a custom colour.

  mactahoe-accent.py            apply the accent currently selected in Settings
  mactahoe-accent.py --watch    same, then keep following the setting (used by the user service)
  mactahoe-accent.py --undo     back to plain MacTahoe-Dark
  mactahoe-accent.py --out DIR --accent NAME    write the result to DIR only, for testing

The shell and GTK 3 theme is a generated copy, ~/.themes/MacTahoe-Dark-accent-NAME; the
original MacTahoe-Dark is never edited. Only ~/.config/gtk-4.0/gtk-Dark.css is patched in
place (original in ~/.local/share/mactahoe-tweaks/). Accent-coloured text on dark becomes white.
After changing CUSTOM: systemctl --user restart mactahoe-accent, then log out and in
"""

# Notes
# - Keep Blur my Shell's popup setting preserve-shell-theme on. Without it, Blur my Shell colours
#   the quick settings tiles itself, and GNOME's stock slate (#6f8396) comes back.
# - GNOME's real slate stays #6f8396. Extensions and apps that ask GNOME for the accent, instead
#   of using the theme, get that value; it cannot be changed from here.
# - The shell does not reload the CSS while the theme name is unchanged, hence the log out above.
import argparse
import colorsys
import os
import re
import shutil
import sys

CUSTOM = "#333827"       # fills: selections, buttons, switches
CUSTOM_LINE = "#a8b290"  # borders and focus rings, which need to stand out from dark grey
SLOT = "slate"           # the Settings swatch that is replaced

ACCENTS = {  # libadwaita's own values
    "blue": "#3584e4", "teal": "#2190a4", "green": "#3a944a", "yellow": "#c88800",
    "orange": "#ed5b00", "red": "#e62d42", "pink": "#d56199", "purple": "#9141ac",
    "slate": "#6f8396",
}
ACCENTS[SLOT] = CUSTOM

HOME = os.path.expanduser("~")
THEMES = f"{HOME}/.themes"
BASE = "MacTahoe-Dark"
PREFIX = f"{BASE}-accent-"
GTK4 = f"{HOME}/.config/gtk-4.0/gtk-Dark.css"
BACKUP = f"{HOME}/.local/share/mactahoe-tweaks/gtk-Dark.css.orig"
MARK = "mactahoe-accent applied"

LINE = re.compile(r"^(-pie-border-color|-gtk-secondary-caret-color|box-shadow|outline(-color)?"
                  r"|border(-(top|bottom|left|right))?(-color)?|border-image)$")
WHITE_BG = re.compile(r"background(-color|-image)?:\s*(?:image\()?(#fff(fff)?\b|white\b|alpha\(#ffffff,\s*0?\.[5-9]"
                      r"|rgba\(255, 255, 255, 0?\.[5-9])", re.I)
# These sit on white (checked quick settings tiles, selected text in info bars), or hide
# their glyph by matching their own fill (the switch).
KEEP_TEXT = re.compile(r"\.quick-toggle|\.toggle-switch|infobar\.\w+[^,]* selection")
COLOR = re.compile(r"#[0-9a-f]{6}\b|rgba\(\d+, \d+, \d+(?=, [\d.]+\))", re.I)
SECONDARY = re.compile(r"suggested-action|restart_button|infobar\.question|nautilus-query-editor", re.I)
SECOND_BLUES = ("#2e7cf7", "#478bf8", "#156df6", "#5f9bf9", "#0960e9")

def rgb(h):
    return [int(h[i:i + 2], 16) for i in (1, 3, 5)]


def lightness(r):
    return colorsys.rgb_to_hls(*[x / 255 for x in r])[1]


def shift(base, delta):
    h, l, s = colorsys.rgb_to_hls(*[x / 255 for x in rgb(base)])
    out = colorsys.hls_to_rgb(h, min(1, max(0, l + delta)), s)
    return "#" + "".join(f"{round(x * 255):02x}" for x in out)


def patch_css(css, kind, accent, report=None):
    """kind: shell, gtk (accent baked in as blue) or gtk4user (uses @accent_bg_color)"""
    fill = ACCENTS[accent]
    line = CUSTOM_LINE if accent == SLOT else fill

    def rule(m):
        sel, body = m.groups()
        name = " ".join(sel.split())
        keep = WHITE_BG.search(body) or KEEP_TEXT.search(sel)
        out = []
        for decl in body.split(";"):
            old, prop = decl, decl.split(":")[0].strip()
            if prop == "color" and not keep:
                use = "#ffffff"
            elif LINE.match(prop) and not WHITE_BG.search(body):
                use = line
            else:
                use = fill

            def blue(c):
                t = c[0]
                r = rgb(t) if t[0] == "#" else [int(x) for x in re.findall(r"\d+", t)]
                h, _, s = colorsys.rgb_to_hls(*[x / 255 for x in r])
                second = t.lower() in SECOND_BLUES
                if second and not SECONDARY.search(sel):
                    return t
                if not second and not (206 < h * 360 < 210 and s > 0.25):
                    return t
                new = use
                if use == fill and t.lower() not in ("#0088ff", "#2e7cf7"):
                    new = shift(fill, (lightness(r) - (0.575 if second else 0.5)) * 0.5)
                return new if t[0] == "#" else "rgba(%d, %d, %d" % tuple(rgb(new))

            if kind == "shell":
                # GNOME resolves -st-accent-color itself; only the replaced swatch needs a value
                if accent == SLOT or use != fill:
                    decl = re.sub(r"-st-accent-color\b", use, decl)
            elif prop == "--accent-color" and "@accent_bg_color" in decl:
                decl = decl.replace("@accent_bg_color", "#ffffff")
            elif prop == "--accent-slate" and SLOT == "slate":
                decl = re.sub(r"#[0-9a-fA-F]{6}", CUSTOM, decl)
            elif not prop.startswith("--"):
                if kind == "gtk4user" and use != fill:
                    decl = decl.replace("@accent_bg_color", use)
                decl = COLOR.sub(blue, decl)
            if report is not None and prop == "color" and decl != old:
                bg = re.findall(r"background[\w-]*:[^;]*", body)
                report.append(f"{name[-110:]} | {decl.strip()} | {' '.join(bg)[:90]}")
            out.append(decl)
        return sel + "{" + ";".join(out) + "}"

    css = re.sub(r"([^{};]+)\{([^{}]*)\}", rule, css)
    if kind != "shell":
        css = re.sub(r"(@define-color \w+ )#0088FF", rf"\g<1>{fill}", css, flags=re.I)
        css += (f"\n@define-color accent_bg_color {fill};\n@define-color accent_fg_color #ffffff;\n"
                "@define-color accent_color #ffffff;\n")
    return css + f"\n/* {MARK} */\n"


def read(path):
    with open(path) as f:
        return f.read()


def write(path, text):
    if os.path.isfile(path) and read(path) == text:
        return
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path + ".tmp", "w") as f:
        f.write(text)
    os.replace(path + ".tmp", path)


def build_theme(accent, dest, report=None):
    base, tmp = f"{THEMES}/{BASE}", dest + ".new"
    shutil.rmtree(tmp, ignore_errors=True)
    os.makedirs(tmp)
    for entry in sorted(os.listdir(base)):
        src = f"{base}/{entry}"
        if entry == "index.theme":
            write(f"{tmp}/{entry}", read(src).replace(BASE, os.path.basename(dest)))
        elif entry in ("gnome-shell", "gtk-3.0", "gtk-4.0"):
            os.mkdir(f"{tmp}/{entry}")
            for sub in os.listdir(src):
                if sub in ("gtk.css", "gtk-dark.css", "gnome-shell.css"):
                    kind = "shell" if entry == "gnome-shell" else "gtk"
                    write(f"{tmp}/{entry}/{sub}", patch_css(read(f"{src}/{sub}"), kind, accent, report))
                elif entry == "gnome-shell" and sub == "assets":
                    shutil.copytree(f"{src}/{sub}", f"{tmp}/{entry}/{sub}")
                    for svg in ("toggle-on", "checkbox", "more-results"):
                        p = f"{tmp}/{entry}/{sub}/{svg}.svg"
                        write(p, re.sub("#0088ff", ACCENTS[accent], read(p), flags=re.I))
                else:
                    os.symlink(f"{src}/{sub}", f"{tmp}/{entry}/{sub}")
        else:
            os.symlink(src, f"{tmp}/{entry}")
    write(f"{tmp}/.generated", MARK + "\n")
    remove_generated(dest)
    os.rename(tmp, dest)


def remove_generated(path):
    if os.path.isfile(f"{path}/.generated"):  # only ever delete what this script made
        shutil.rmtree(path)


def gtk4_source():
    text = read(GTK4)
    return read(BACKUP) if MARK in text else text


def settings():
    from gi.repository import Gio
    return (Gio.Settings.new("org.gnome.desktop.interface"),
            Gio.Settings.new("org.gnome.shell.extensions.user-theme"))


def switch(iface, shell, name):
    """Select theme NAME, unless the user has moved to a theme that is not MacTahoe-Dark."""
    from gi.repository import Gio
    for s, key in ((iface, "gtk-theme"), (shell, "name")):
        cur = s.get_string(key)
        if cur != name and (cur == BASE or cur.startswith(PREFIX)):
            s.set_string(key, name)
    Gio.Settings.sync()


def apply(iface, shell):
    accent = iface.get_string("accent-color")
    source = gtk4_source()
    if MARK not in read(GTK4):
        os.makedirs(os.path.dirname(BACKUP), exist_ok=True)
        shutil.copy2(GTK4, BACKUP)
    write(GTK4, patch_css(source, "gtk4user", accent))
    build_theme(accent, f"{THEMES}/{PREFIX}{accent}")
    switch(iface, shell, PREFIX + accent)
    in_use = {iface.get_string("gtk-theme"), shell.get_string("name"), PREFIX + accent}
    for d in os.listdir(THEMES):
        if d.startswith(PREFIX) and d not in in_use:
            remove_generated(f"{THEMES}/{d}")
    print(f"accent {accent}: {ACCENTS[accent]}", flush=True)


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawTextHelpFormatter)
    ap.add_argument("--watch", action="store_true")
    ap.add_argument("--undo", action="store_true")
    ap.add_argument("--out")
    ap.add_argument("--accent", default=SLOT, choices=ACCENTS)
    a = ap.parse_args()
    if a.out:
        report = []
        os.makedirs(a.out, exist_ok=True)
        write(f"{a.out}/gtk4user.css", patch_css(gtk4_source(), "gtk4user", a.accent, report))
        report.append("=== theme")
        build_theme(a.accent, f"{a.out}/theme", report)
        print("\n".join(dict.fromkeys(report)))
        return
    iface, shell = settings()
    if a.undo:
        switch(iface, shell, BASE)
        if MARK in read(GTK4):
            shutil.copy2(BACKUP, GTK4)
        for d in os.listdir(THEMES):
            if d.startswith(PREFIX):
                remove_generated(f"{THEMES}/{d}")
        print("restored plain", BASE)
        return
    apply(iface, shell)
    if a.watch:
        from gi.repository import GLib
        pending = [0]

        def fire():
            pending[0] = 0
            try:
                apply(iface, shell)
            except Exception as e:  # keep following the setting
                print("failed:", e, file=sys.stderr, flush=True)
            return False

        def changed(*_):
            if pending[0]:
                GLib.source_remove(pending[0])
            pending[0] = GLib.timeout_add(250, fire)

        iface.connect("changed::accent-color", changed)
        GLib.MainLoop().run()


main()
