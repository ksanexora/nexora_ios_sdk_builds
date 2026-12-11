// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "NexoraSDK",

    platforms: [.iOS(.v15)],

    products: [
        .library(name: "NexoraSDK", targets: ["NexoraSDKWrapper"]),
        .library(name: "NexoraLiveActivityShared", targets: ["NexoraLiveActivityShared"]),
        .library(name: "NexoraLiveActivityRuntime", targets: ["NexoraLiveActivityRuntime"]),
        .library(name: "NexoraLiveActivityWidgets", targets: ["NexoraLiveActivityWidgets"])
    ],

    targets: [
        .binaryTarget(
            name: "NexoraSDK",
            url: "https://github.com/ksanexora/nexora_ios_sdk_builds/releases/download/0.0.44/NexoraSDK.xcframework.zip",
            checksum: "35276f01a41742988f84632c79f2abbf5d1571eaa6350dc787d5a3eafb43c50e"
        ),

        .target(name: "NexoraLiveActivityShared"),

        .target(
            name: "NexoraLiveActivityRuntime",
            dependencies: ["NexoraLiveActivityShared"]
        ),

        .target(
            name: "NexoraSDKWrapper",
            dependencies: [
                "NexoraSDKBinary",
                "NexoraLiveActivityRuntime",
                "NexoraLiveActivityShared"
            ]
        ),

        .target(
            name: "NexoraLiveActivityWidgets",
            dependencies: ["NexoraLiveActivityShared"],
            resources: [.process("Resources")]
        )
    ]
)