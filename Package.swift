// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "MenuBarToggle",
    platforms: [.macOS(.v13)],
    targets: [
        .executableTarget(
            name: "MenuBarToggle",
            path: "Sources/MenuBarToggle",
            exclude: ["Info.plist"],
            linkerSettings: [
                .unsafeFlags(["-Xlinker", "-sectcreate",
                              "-Xlinker", "__TEXT",
                              "-Xlinker", "__info_plist",
                              "-Xlinker", "Sources/MenuBarToggle/Info.plist"])
            ]
        )
    ]
)
