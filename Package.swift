// swift-tools-version: 5.9
import PackageDescription

// 0.0.54 updates the NexoraSDK runtime binary while preserving SDK-owned widget products.
let package = Package(
    name: "NexoraSDK",
    platforms: [.iOS(.v15)],
    products: [
        .library(name: "NexoraSDK", targets: ["NexoraSDK"]),
        .library(name: "NexoraLiveActivityShared", targets: ["NexoraLiveActivityShared"]),
        .library(name: "NexoraLiveActivityWidgets", targets: ["NexoraLiveActivityWidgets"])
    ],
    targets: [
        .binaryTarget(name: "NexoraSDK",
            url: "https://github.com/ksanexora/nexora_ios_sdk_builds/releases/download/0.0.54/NexoraSDK.xcframework.zip",
            checksum: "28266fdf60bcd60989871377fe3297c1f3551d592ff16460b292ce034998895d"),
        .target(name: "NexoraLiveActivityShared"),
        .target(name: "NexoraLiveActivityWidgets", dependencies: ["NexoraLiveActivityShared"],
                resources: [.process("Resources")])
    ]
)
