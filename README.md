# MenuBarToggle

A minimal macOS menu bar app that toggles "Automatically hide and show the menu bar" between **Never** and **Always** with a single click.

## How It Works

- Lives in the menu bar as a status item (no dock icon)
- Clicking the icon toggles `_HIHideMenuBar` in `NSGlobalDomain` and restarts ControlCenter to apply
- Icon reflects the current state using SF Symbols:
  - `menubar.rectangle` — menu bar visible
  - `menubar.arrow.up.rectangle` — menu bar hidden

## Requirements

- macOS 13+
- Swift 5.9+

## Build & Install

```sh
# Build
make build

# Install to ~/Applications as an .app bundle
make install

# Clean
make clean
```

## Run

After `make install`, open `~/Applications/MenuBarToggle.app`, or run the binary directly:

```sh
.build/release/MenuBarToggle
```
