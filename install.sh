#!/usr/bin/env bash
# Install clipkeep for the current user:
#   - the `clipkeep` command on PATH
#   - start at login
#   - Ctrl+Alt+V opens the clipboard history
# Run with --uninstall to remove all three.
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
bin="$HOME/.local/bin/clipkeep"
autostart="$HOME/.config/autostart/clipkeep.desktop"
shortcut="<Control><Alt>v"

keys_schema="org.gnome.settings-daemon.plugins.media-keys"
key_path="/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/clipkeep/"

stop_daemon() {
    pkill -u "$USER" -f '[c]lipkeep --daemon' 2>/dev/null || true
    pkill -u "$USER" -f '[s]nap-paste --watch' 2>/dev/null || true   # old name
}

# Add or remove our entry in GNOME's list of custom shortcuts, leaving any
# other custom shortcuts in place.
edit_shortcut_list() {
    local action="$1" current updated
    current="$(gsettings get "$keys_schema" custom-keybindings)"
    updated="$(/usr/bin/python3 -c '
import ast, sys
action, raw, path = sys.argv[1:4]
paths = ast.literal_eval(raw.replace("@as ", "", 1))
paths = [p for p in paths if p != path]
if action == "add":
    paths.append(path)
print(paths)' "$action" "$current" "$key_path")"
    gsettings set "$keys_schema" custom-keybindings "$updated"
}

have_gnome_shortcuts() {
    command -v gsettings >/dev/null && gsettings list-keys "$keys_schema" >/dev/null 2>&1
}

if [[ "${1:-}" == "--uninstall" ]]; then
    stop_daemon
    rm -f "$bin" "$autostart"
    if have_gnome_shortcuts; then
        gsettings reset-recursively "$keys_schema.custom-keybinding:$key_path" || true
        edit_shortcut_list remove
    fi
    echo "clipkeep removed."
    exit 0
fi

/usr/bin/python3 -c "import gi; gi.require_version('Gtk', '4.0')" 2>/dev/null || {
    echo "Missing GTK 4 Python bindings. Install with: sudo apt install python3-gi gir1.2-gtk-4.0" >&2
    exit 1
}

# Clean up the tool's previous name, snap-paste.
stop_daemon
rm -f "$HOME/.local/bin/snap-paste" "$HOME/.config/autostart/snap-paste.desktop"

mkdir -p "$(dirname "$bin")" "$(dirname "$autostart")"
chmod +x "$here/clipkeep"
ln -sf "$here/clipkeep" "$bin"

cat > "$autostart" <<DESKTOP
[Desktop Entry]
Type=Application
Name=clipkeep
Comment=Clipboard history and pasteable screenshots
Exec=$bin --daemon
Icon=edit-paste
X-GNOME-Autostart-enabled=true
NoDisplay=true
DESKTOP

if have_gnome_shortcuts; then
    edit_shortcut_list add
    gsettings set "$keys_schema.custom-keybinding:$key_path" name "Clipboard history (clipkeep)"
    gsettings set "$keys_schema.custom-keybinding:$key_path" command "$bin"
    gsettings set "$keys_schema.custom-keybinding:$key_path" binding "$shortcut"
    shortcut_note="Press Ctrl+Alt+V for your clipboard history."
else
    shortcut_note="Could not set a shortcut here; bind a key to: $bin"
fi

setsid nohup "$bin" --daemon >/dev/null 2>&1 &
echo "clipkeep installed and running. $shortcut_note"
