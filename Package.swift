// swift-tools-version: 5.9
import PackageDescription

// 0.0.50 updates the NexoraSDK runtime binary while preserving SDK-owned widget products.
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
            url: "https://github.com/ksanexora/nexora_ios_sdk_builds/releases/download/0.0.50/NexoraSDK.xcframework.zip",
            checksum: "d5f34e8ee599e7108e77a9f0a9d4903a888d32d9fa99b86a4054804a4fd5c536"),
        .target(name: "NexoraLiveActivityShared"),
        .target(name: "NexoraLiveActivityWidgets", dependencies: ["NexoraLiveActivityShared"],
                resources: [.process("Resources")])
    ]
)