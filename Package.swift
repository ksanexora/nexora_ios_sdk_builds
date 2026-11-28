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
            url: "https://github.com/ksanexora/nexora_ios_sdk_builds/releases/download/0.0.34/NexoraSDK.xcframework.zip",
            checksum: "dc0c2d9ff06d00e41cd0daee5eca0df5809b94c33e617c4e0bcf033250697376"
        )
    ]
)