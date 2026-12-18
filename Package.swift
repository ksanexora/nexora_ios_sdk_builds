// swift-tools-version: 5.9
import PackageDescription

// 0.0.51 updates the NexoraSDK runtime binary while preserving SDK-owned widget products.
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
            url: "https://github.com/ksanexora/nexora_ios_sdk_builds/releases/download/0.0.51/NexoraSDK.xcframework.zip",
            checksum: "89e304a7d4da0c656f1426fc86f319827cfc006790d9eec7b3e00d66413778aa"),
        .target(name: "NexoraLiveActivityShared"),
        .target(name: "NexoraLiveActivityWidgets", dependencies: ["NexoraLiveActivityShared"],
                resources: [.process("Resources")])
    ]
)