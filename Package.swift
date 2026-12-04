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
            url: "https://github.com/ksanexora/nexora_ios_sdk_builds/releases/download/0.0.39/NexoraSDK.xcframework.zip",
            checksum: "2e218dfa132eeb37ee9efd3e9620a75900da7554e1303a5b3e6c70baabf66f7a"
        )
    ]
)