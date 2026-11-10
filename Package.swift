// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "NexoraSDK",
    platforms: [
        .iOS(.v15)
    ],
    products: [
        .library(
            name: "NexoraSDK",
            targets: ["NexoraSDK"]
        )
    ],
    targets: [
        .binaryTarget(
            name: "NexoraSDK",
            url: "https://github.com/ksanexora/nexora_ios_sdk_builds/releases/download/0.0.33/NexoraSDK.xcframework.zip",
            checksum: "aa6816ad89bb5010e1f2a17a3d1a2a24a7434118949934555671d70876ef8cd1"
        )
    ]
)