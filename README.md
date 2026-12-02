# snap-paste

Take a screenshot on Ubuntu and paste it straight into a terminal.

A terminal can only paste text, so a copied image has nowhere to go. snap-paste
watches the screenshots folder and, each time a screenshot is saved, puts two
things on the clipboard at once:

- the **file path** as text - what a terminal gets
- the **image** itself - what a browser, chat app or editor gets

## Use

1. Press `PrtSc`, select an area, capture - exactly as normal.
2. Paste. `Ctrl+Shift+V` in a terminal gives the path; `Ctrl+V` elsewhere gives the image.

Other commands:

```
snap-paste --last                # put the most recent screenshot back on the clipboard
snap-paste picture.png           # put any image on the clipboard
snap-paste --watch --mode path   # watch, but copy the path only (or: image)
```

## Install

```
./install.sh               # adds the command, starts it now and at every login
./install.sh --uninstall
```

Needs only what Ubuntu 24.04 ships: Python 3 with GTK 4 bindings.

## How it works

- A `Gio.FileMonitor` watches `~/Pictures/Screenshots`. A new file is copied once
  it is complete (a PNG must end with its `IEND` chunk), so half-written files
  are never picked up.
- The clipboard holds one offer with several formats (`image/png`, `text/plain`).
  The pasting app picks the one it understands.
- On Wayland a background program may not set the clipboard, so snap-paste talks
  to the clipboard through XWayland, which allows it, and GNOME mirrors it to
  Wayland apps.
- Nothing is kept by a clipboard manager: the watcher itself serves the data,
  and simply loses the clipboard when you copy something else.

## Why not capture the screen itself?

GNOME on Wayland refuses screenshot requests from background programs unless a
system permission is loosened. Letting the desktop take the screenshot and
reacting to the saved file needs no permission at all.

## Ideas for later

- Tray icon with the last few screenshots to re-copy
- Auto-delete screenshots older than N days
- Optional annotate step (arrows, blur) before copying
