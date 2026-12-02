#!/usr/bin/env bash
# Install snap-paste for the current user: command on PATH + start at login.
# Run with --uninstall to remove both.
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
bin="$HOME/.local/bin/snap-paste"
autostart="$HOME/.config/autostart/snap-paste.desktop"

stop_watcher() { pkill -u "$USER" -f '[s]nap-paste --watch' 2>/dev/null || true; }

if [[ "${1:-}" == "--uninstall" ]]; then
    stop_watcher
    rm -f "$bin" "$autostart"
    echo "snap-paste removed."
    exit 0
fi

/usr/bin/python3 -c "import gi; gi.require_version('Gtk', '4.0')" 2>/dev/null || {
    echo "Missing GTK 4 Python bindings. Install with: sudo apt install python3-gi gir1.2-gtk-4.0" >&2
    exit 1
}

mkdir -p "$(dirname "$bin")" "$(dirname "$autostart")"
chmod +x "$here/snap-paste"
ln -sf "$here/snap-paste" "$bin"

cat > "$autostart" <<DESKTOP
[Desktop Entry]
Type=Application
Name=snap-paste
Comment=Put new screenshots on the clipboard as a path and an image
Exec=$bin --watch
Icon=camera-photo
X-GNOME-Autostart-enabled=true
NoDisplay=true
DESKTOP

stop_watcher
setsid nohup "$bin" --watch >/dev/null 2>&1 &
echo "snap-paste installed and watching. Press PrtSc, select, then paste."
