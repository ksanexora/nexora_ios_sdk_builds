// swift-tools-version: 5.9
import PackageDescription

// 0.0.49 updates the NexoraSDK runtime binary while preserving SDK-owned widget products.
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
            url: "https://github.com/ksanexora/nexora_ios_sdk_builds/releases/download/0.0.49/NexoraSDK.xcframework.zip",
            checksum: "616fecbc4ae9895ca7eeb2c3d4b093e3515a0c9601850d64ea1d521b5ced6a94"),
        .target(name: "NexoraLiveActivityShared"),
        .target(name: "NexoraLiveActivityWidgets", dependencies: ["NexoraLiveActivityShared"],
                resources: [.process("Resources")])
    ]
)