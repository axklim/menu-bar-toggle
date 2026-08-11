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
- Swift 5.9+ (the Xcode Command Line Tools are enough — full Xcode is not needed)

## Install

There is no prebuilt binary; MenuBarToggle compiles from source either way, which takes
a few seconds. Building locally also means no Gatekeeper prompt about an unverified
developer.

### Homebrew

The formula lives in this repository, so the tap is this repo:

```sh
brew tap axklim/menu-bar-toggle https://github.com/axklim/menu-bar-toggle
brew trust --formula axklim/menu-bar-toggle/menu-bar-toggle
brew install axklim/menu-bar-toggle/menu-bar-toggle
```

Homebrew does not put apps in `/Applications`. To reach MenuBarToggle from Finder,
Spotlight and Login Items, symlink it:

```sh
ln -sfn "$(brew --prefix menu-bar-toggle)/MenuBarToggle.app" /Applications/MenuBarToggle.app
```

Or start it straight from the terminal — the formula also installs a launcher:

```sh
menu-bar-toggle &
```

### From source

```sh
git clone https://github.com/axklim/menu-bar-toggle.git && cd menu-bar-toggle
make install     # builds and installs to ~/Applications/MenuBarToggle.app
```

## Development

```sh
make build       # swift build -c release
make bundle      # assemble .build/release/MenuBarToggle.app
make install     # copy the bundle to ~/Applications (override with APP_DEST=...)
make clean
```

`make install` is also what the Homebrew formula runs, with `APP_DEST` pointed at the
brew prefix, so the bundle layout has a single definition.

### Releasing

Homebrew resolves the formula to a tag tarball plus its sha256, so a published tag is a
prerequisite:

1. Bump `CFBundleShortVersionString` and `CFBundleVersion` in `Sources/MenuBarToggle/Info.plist`.
2. Tag and push, then create a GitHub release from the tag:

   ```sh
   git tag v0.1.0 && git push origin v0.1.0
   gh release create v0.1.0 --generate-notes
   ```

3. Compute the tarball checksum:

   ```sh
   curl -sL https://github.com/axklim/menu-bar-toggle/archive/refs/tags/v0.1.0.tar.gz | shasum -a 256
   ```

4. Put the new `url` and `sha256` in `Formula/menu-bar-toggle.rb` and commit to `main`.

Users pick the release up with `brew update && brew upgrade menu-bar-toggle`. Never move
a published tag: Homebrew caches by sha256, so a moved tag fails with a checksum mismatch
on every other machine.
