// swift-tools-version: 6.4

import PackageDescription

/// The same rules for all our code.
let settings: [SwiftSetting] = [
    .strictMemorySafety(),
    .treatAllWarnings(as: .error),
    .enableUpcomingFeature("ExistentialAny"),
    .enableUpcomingFeature("InternalImportsByDefault"),
    .enableUpcomingFeature("MemberImportVisibility")
]

let package = Package(
    name: "DoomKit",
    platforms: [.macOS(.v27)],
    products: [
        .library(
            name: "DoomKit",
            targets: ["DoomKit"]
        )
    ],
    targets: [
        .target(
            name: "DoomKit",
            resources: [.process("Resources")],
            swiftSettings: settings
        ),
        .executableTarget(
            name: "wadlist",
            dependencies: ["DoomKit"],
            swiftSettings: settings
        ),
        .testTarget(
            name: "DoomKitTests",
            dependencies: ["DoomKit"],
            swiftSettings: settings
        )
    ]
)
