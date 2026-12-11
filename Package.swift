// swift-tools-version: 5.9
import PackageDescription

// 0.0.47 updates the NexoraSDK runtime binary while preserving SDK-owned widget products.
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
            url: "https://github.com/ksanexora/nexora_ios_sdk_builds/releases/download/0.0.47/NexoraSDK.xcframework.zip",
            checksum: "005d6aefa755c31bd3731adbce5558b2f2bcd5a49d06f8cc533e0cbdf799b2e6"),
        .target(name: "NexoraLiveActivityShared"),
        .target(name: "NexoraLiveActivityWidgets", dependencies: ["NexoraLiveActivityShared"],
                resources: [.process("Resources")])
    ]
)