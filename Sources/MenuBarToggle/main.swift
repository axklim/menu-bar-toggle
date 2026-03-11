import AppKit

class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem!
    private var isMenuBarHidden = false

    func applicationDidFinishLaunching(_ notification: Notification) {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)

        guard let button = statusItem.button else { return }
        button.action = #selector(toggle)
        button.target = self

        isMenuBarHidden = readState()
        updateIcon()
    }

    private func readState() -> Bool {
        let proc = Process()
        proc.executableURL = URL(fileURLWithPath: "/usr/bin/defaults")
        proc.arguments = ["read", "NSGlobalDomain", "_HIHideMenuBar"]
        let pipe = Pipe()
        proc.standardOutput = pipe
        proc.standardError = FileHandle.nullDevice
        try? proc.run()
        proc.waitUntilExit()
        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        let output = String(data: data, encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines)
        return output == "1"
    }

    @objc private func toggle() {
        isMenuBarHidden.toggle()

        let write = Process()
        write.executableURL = URL(fileURLWithPath: "/usr/bin/defaults")
        write.arguments = ["write", "NSGlobalDomain", "_HIHideMenuBar", "-bool", isMenuBarHidden ? "true" : "false"]
        try? write.run()
        write.waitUntilExit()

        let kill = Process()
        kill.executableURL = URL(fileURLWithPath: "/usr/bin/killall")
        kill.arguments = ["ControlCenter"]
        kill.standardError = FileHandle.nullDevice
        try? kill.run()
        kill.waitUntilExit()

        updateIcon()
    }

    private func updateIcon() {
        guard let button = statusItem.button else { return }
        let name = isMenuBarHidden ? "menubar.arrow.up.rectangle" : "menubar.rectangle"
        if let img = NSImage(systemSymbolName: name, accessibilityDescription: "Menu Bar Toggle") {
            img.isTemplate = true
            button.image = img
        }
    }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.run()
