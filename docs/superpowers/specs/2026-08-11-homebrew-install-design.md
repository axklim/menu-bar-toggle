# Homebrew install for MenuBarToggle — design

Date: 2026-08-11

## Goal

Let people install MenuBarToggle with `brew install` instead of cloning the repo and
running `make install` by hand. Follows the pattern already used by
[mbright](https://github.com/axklim/mbright) and mynah.

## Distribution shape

A **formula** in this repository at `Formula/menu-bar-toggle.rb`, built from source.
Homebrew accepts any repository as a tap when given its URL, so the install is three
commands rather than one:

```sh
brew tap axklim/menu-bar-toggle https://github.com/axklim/menu-bar-toggle
brew trust --formula axklim/menu-bar-toggle/menu-bar-toggle
brew install axklim/menu-bar-toggle/menu-bar-toggle
```

`brew trust` is required as of Homebrew 6: non-official tap formulae are not loaded until
trusted (see `brew trust --help`, docs.brew.sh/Tap-Trust).

Two alternatives were considered and rejected:

- **A cask with a prebuilt `.app`.** One-command install straight into `/Applications`
  and no compile wait, but every release would need a built and zipped bundle attached
  to a GitHub release, and an unsigned, un-notarized download is quarantined by
  Gatekeeper — users would hit "cannot be opened because the developer cannot be
  verified". Building from source sidesteps quarantine entirely.
- **A formula installing only the bare executable.** The `Info.plist` is linked into the
  binary's `__TEXT,__info_plist` section, so `LSUIElement` applies and the raw binary
  does run as a dock-less status-item app. But with no `.app` bundle there is nothing to
  find in Spotlight or add to Login Items.

homebrew-core is not an option: it has a notability bar (roughly 75+ stars) this repo
does not clear.

## The formula

```ruby
class MenuBarToggle < Formula
  desc "Menu bar app that toggles the macOS auto-hide menu bar"
  homepage "https://github.com/axklim/menu-bar-toggle"
  url "https://github.com/axklim/menu-bar-toggle/archive/refs/tags/v0.1.0.tar.gz"
  sha256 "<sha256 of the published tarball>"
  license "MIT"
  head "https://github.com/axklim/menu-bar-toggle.git", branch: "main"

  depends_on macos: :ventura

  def install
    system "make", "install", "APP_DEST=#{prefix}", "SWIFT_FLAGS=--disable-sandbox"
    bin.install_symlink prefix/"MenuBarToggle.app/Contents/MacOS/MenuBarToggle" => "menu-bar-toggle"
  end
end
```

Decisions worth recording:

- **Build from source, no prebuilt binary.** `brew install` compiles for a few seconds
  instead of unpacking instantly. In exchange there is no code signing, no notarization,
  and no release CI to maintain. Homebrew already requires the Command Line Tools, which
  is all the build needs.
- **No `depends_on xcode`.** The conventional-looking `depends_on xcode: [..., :build]`
  is deliberately omitted: Homebrew's Xcode requirement is satisfied only by a full
  Xcode.app, a ~10 GB install this package does not need.
- **`depends_on macos: :ventura`** mirrors `Package.swift`'s `.macOS(.v13)`.
- **`--disable-sandbox`** turns off SwiftPM's own sandbox, which cannot start nested
  inside Homebrew's build sandbox. Homebrew's own sandbox stays on.
- **The formula delegates to `make install`** with `APP_DEST` pointed at the brew prefix,
  so the bundle layout has one definition shared with the from-source path. Assembling
  the bundle in Ruby instead would duplicate it, and the ordering worry that argues for
  self-containment (the tag tarball must already carry the make target) does not apply
  when the tag is cut after this change lands.
- **`bin.install_symlink` for a `menu-bar-toggle` launcher.** Brew-specific, so it stays
  in the formula rather than the Makefile.
- **`caveats` explains the `/Applications` symlink.** Homebrew formulae do not write to
  `/Applications` — that is cask territory — so the app lands in the brew prefix and the
  symlink is the user's choice. This also covers autostart: once symlinked it can be
  added to System Settings → Login Items. A `service do` block (a LaunchAgent) would do
  it without the symlink, but is not worth the extra moving part.
- **The `test` block does not launch the app.** A status-item accessory needs a GUI
  session and would leave a process running, so the test asserts the bundle is
  well-formed instead: executable bit, `plutil -lint` on the plist, `LSUIElement`
  present.

### Makefile changes

`bundle` is split out of `install` as its own target, and `install` depends on `bundle`
rather than listing `build bundle` side by side — Homebrew invokes `make` with `-j`, and
as sibling prerequisites the two ran in parallel, so `bundle` tried to copy a binary
`build` had not linked yet. `SWIFT_FLAGS` and `APP_DEST` are the two overrides the
formula needs.

### Known rough edge

SwiftPM warns twice during a brew build that `~/Library/org.swift.swiftpm` is not
writable and that user-level caching is disabled. That is the sandbox working as
intended. Redirecting `HOME` does not silence it — on macOS SwiftPM resolves the home
directory from the passwd database, not `$HOME` — so no attempt is made to.

## Versioning

Tag `v0.1.0`, with `Info.plist` carrying a matching `CFBundleShortVersionString` and
`CFBundleVersion` (previously `1.0`). A `LICENSE` (MIT) is added so the formula's
`license "MIT"` refers to something real.

## Release mechanics

1. Bump the two version keys in `Sources/MenuBarToggle/Info.plist`.
2. Tag, push, and create a GitHub release from the tag.
3. `curl -sL <tag tarball> | shasum -a 256`.
4. Fill `url` and `sha256` into the formula and commit to `main`.

Users upgrade with `brew update && brew upgrade menu-bar-toggle`. A published tag must
never be moved: Homebrew caches by sha256, so a moved tag produces a checksum mismatch
on other machines. The README records this sequence.

## Verification

Homebrew 6.0.16 is installed on the development machine, so the formula was tested
rather than assumed. Homebrew 6 rejects a standalone formula file
("requires formulae to be in a tap"), so verification ran through a scratch tap
(`brew tap-new`) with `url` pointed at a local tarball of the working tree:

- `brew install` — succeeded, 6 s build
- `brew test menu-bar-toggle` — passed
- `brew audit --strict --formula ...` — clean
- `open "$(brew --prefix menu-bar-toggle)/MenuBarToggle.app"` — launched with
  `ApplicationType=UIElement` from `/opt/homebrew/opt/menu-bar-toggle/MenuBarToggle.app`,
  confirming a dock-less menu bar app, then quit cleanly
- after the tag is published: the real `brew tap <url>` + `brew install` path

## Out of scope

Bottles (prebuilt binaries), release automation via CI, signing and notarization, a
homebrew-core submission, and a `service do` LaunchAgent for autostart. Each becomes
worth doing if the project picks up users; none is needed to make `brew install` work
today.
