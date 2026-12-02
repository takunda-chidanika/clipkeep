# clipkeep

Clipboard history and pasteable screenshots for Ubuntu.

Ubuntu forgets what you copied the moment you copy something else, and a
screenshot cannot be pasted into a terminal. clipkeep fixes both with one small
background program.

- **Clipboard history** - remembers the last **10** things you copied, text and
  images. Press `Ctrl+Alt+V` to pick an older one.
- **Pasteable screenshots** - every screenshot you take lands on the clipboard
  as both an image and its file path, so it pastes into a terminal as a path
  and into a browser or chat app as a picture.

## Use

**History:** press `Ctrl+Alt+V`.

| Key | Does |
|---|---|
| `Up` / `Down`, `Enter` | choose an item and copy it |
| `1`-`9`, `0` | copy that item straight away (`0` is the tenth) |
| `Del` | remove the selected item |
| `Esc` | close |

Then paste as usual: `Ctrl+V`, or `Ctrl+Shift+V` in a terminal.

Drag any edge of the window to resize it. The size is remembered.

**Screenshots:** press `PrtSc`, select an area, capture - exactly as normal -
then paste.

From a terminal:

```
clipkeep --list       # print the history
clipkeep --pick 3     # put item 3 back on the clipboard
clipkeep --clear      # forget everything
clipkeep --last       # copy the most recent screenshot again
clipkeep picture.png  # copy any image file
```

## Install

```
./install.sh               # command, start at login, Ctrl+Alt+V shortcut
./install.sh --uninstall
```

Needs only what Ubuntu 24.04 ships: Python 3 with GTK 4 bindings.

## Privacy

History is kept **in memory only**. Nothing you copy is written to disk, and
the history is gone when you log out.

Anything you copy is remembered until ten newer items push it out, and that
includes passwords. After copying something sensitive, press `Del` on it in the
picker or run `clipkeep --clear`.

## How it works

- One background process (a single-instance `Gtk.Application`). Running
  `clipkeep` again hands the request to that process, which is how the shortcut
  opens the picker instantly.
- It listens for clipboard changes and reads each new item: text if there is
  any, otherwise a PNG image. Copying something already in the list moves it to
  the top instead of adding a duplicate.
- A `Gio.FileMonitor` watches `~/Pictures/Screenshots`. A new file is copied
  once it is complete (a PNG must end with its `IEND` chunk), so half-written
  files are never picked up.
- On Wayland a background program may not use the clipboard, so clipkeep talks
  to it through XWayland, which allows it, and GNOME mirrors it to and from
  Wayland apps.

## Tests

```
/usr/bin/python3 -m unittest discover -s tests -v
```

## Ideas for later

- Pin items so they survive the limit of ten
- Search box in the picker
- Recognise password-manager copies and skip them
