class MenuBarToggle < Formula
  desc "Menu bar app that toggles the macOS auto-hide menu bar"
  homepage "https://github.com/axklim/menu-bar-toggle"
  url "https://github.com/axklim/menu-bar-toggle/archive/refs/tags/v0.1.0.tar.gz"
  sha256 "PLACEHOLDER_SHA256"
  license "MIT"
  head "https://github.com/axklim/menu-bar-toggle.git", branch: "main"

  # Package.swift targets .macOS(.v13).
  depends_on macos: :ventura

  # Builds with the Command Line Tools alone, so no `depends_on xcode`: Homebrew's Xcode
  # requirement is only satisfied by a full Xcode.app, a ~10 GB install for nothing.
  def install
    # SwiftPM warns that ~/Library/org.swift.swiftpm is not writable and disables
    # user-level caching, which is what a sandboxed build wants anyway. Redirecting
    # HOME does not silence it: on macOS SwiftPM resolves the home directory from the
    # passwd database, not from $HOME.

    # --disable-sandbox: a brew build is already sandboxed, and the nested sandbox-exec
    # SwiftPM uses cannot start inside it. Going through `make install` keeps one
    # definition of how the .app bundle is assembled.
    system "make", "install", "APP_DEST=#{prefix}", "SWIFT_FLAGS=--disable-sandbox"

    # The Info.plist is also linked into the binary's __info_plist section, so the bare
    # executable runs as a status-item accessory too.
    bin.install_symlink prefix/"MenuBarToggle.app/Contents/MacOS/MenuBarToggle" => "menu-bar-toggle"
  end

  def caveats
    <<~EOS
      MenuBarToggle.app was installed to:
        #{opt_prefix}/MenuBarToggle.app

      To reach it from Finder, Spotlight and Login Items, symlink it:
        ln -sfn #{opt_prefix}/MenuBarToggle.app /Applications/MenuBarToggle.app

      Or start it straight from the terminal:
        menu-bar-toggle &
    EOS
  end

  test do
    app = prefix/"MenuBarToggle.app"
    assert_predicate app/"Contents/MacOS/MenuBarToggle", :executable?

    # A status-item accessory cannot be launched headlessly, so check that what was
    # installed is a well-formed, dock-less app bundle instead.
    system "/usr/bin/plutil", "-lint", app/"Contents/Info.plist"
    assert_match "LSUIElement", (app/"Contents/Info.plist").read
  end
end
