// swift-tools-version: 6.4

import PackageDescription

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
            swiftSettings: [
                .strictMemorySafety(),
                .treatAllWarnings(as: .error),
                .enableUpcomingFeature("ExistentialAny"),
                .enableUpcomingFeature("InternalImportsByDefault"),
                .enableUpcomingFeature("MemberImportVisibility")
            ]
        ),
        .testTarget(
            name: "DoomKitTests",
            dependencies: ["DoomKit"]
        )
    ]
)
