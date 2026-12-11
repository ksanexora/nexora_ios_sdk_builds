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
            url: "https://github.com/ksanexora/nexora_ios_sdk_builds/releases/download/0.0.45/NexoraSDK.xcframework.zip",
            checksum: "09778c36fcca279796272d2143412dc1d6b6f812713a1b86340285c127bfac3a"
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