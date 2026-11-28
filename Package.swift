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
            url: "https://github.com/ksanexora/nexora_ios_sdk_builds/releases/download/0.0.35/NexoraSDK.xcframework.zip",
            checksum: "f4fc1b2101a83ad88efc4284387bc89370cbe0c3fcda322545171f80e7d148a1"
        )
    ]
)