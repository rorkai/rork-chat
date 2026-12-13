// swift-tools-version: 6.2

import PackageDescription

let swiftSettings: [SwiftSetting] = [
    .enableUpcomingFeature("ExistentialAny"),
    .enableUpcomingFeature("InternalImportsByDefault"),
    .enableUpcomingFeature("MemberImportVisibility"),
]

let package = Package(
    name: "rork-chat",
    platforms: [.iOS(.v26)],
    products: [
        .library(name: "RorkChat", targets: ["RorkChat"])
    ],
    targets: [
        .target(
            name: "RorkChat",
            path: "ios/RorkChat",
            swiftSettings: swiftSettings
        ),
        .testTarget(
            name: "RorkChatTests",
            dependencies: ["RorkChat"],
            path: "ios/RorkChatTests",
            swiftSettings: swiftSettings
        ),
    ],
    swiftLanguageModes: [.v6]
)
