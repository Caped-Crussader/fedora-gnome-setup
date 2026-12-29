#!/usr/bin/env bash
# VS Code colours, icons, fonts and see-through window
source "$(dirname "$0")/../lib/common.sh"

command -v code >/dev/null || die "VS Code is not installed; run: ./install.sh packages"
while read -r ext; do
    code --install-extension "$ext" --force || warn "VS Code extension not installed: $ext"
done < "$FILES/vscode/extensions.txt"

put "$FILES/vscode/vibrancy.css" "$DATA/vscode-vibrancy.css"
settings="$HOME/.config/Code/User/settings.json"
backup "$settings"
python3 - "$FILES/vscode/settings.json" "$settings" "$DATA" <<'P' || warn "Your VS Code settings.json has comments or errors, so it was left alone. Merge files/vscode/settings.json by hand."
import json, os, re, sys
src, dest, data = sys.argv[1:]
new = json.loads(open(src).read().replace("@DATA@", data))
old = {}
if os.path.exists(dest):
    text = open(dest).read()
    try:
        old = json.loads(re.sub(r",(\s*[}\]])", r"\1", text)) if text.strip() else {}
    except ValueError:
        sys.exit(1)
for k, v in new.items():
    old[k] = {**old[k], **v} if isinstance(v, dict) and isinstance(old.get(k), dict) else v
os.makedirs(os.path.dirname(dest), exist_ok=True)
with open(dest, "w") as f:
    json.dump(old, f, indent=4)
    f.write("\n")
P
warn "VS Code: press Ctrl+Shift+P and run 'Enable Vibrancy' (repeat after each VS Code update)"
